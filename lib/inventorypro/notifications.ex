defmodule Inventorypro.Notifications do
  @moduledoc """
  The Notifications context — in-app (DB-backed) notifications per user.

  PRE-EMBEDDED (dormant) feature: ships working in the golden template. Apps
  activate it (link the bell + create notifications from their own events)
  rather than regenerating it. No email/push — purely in-app.

      # create one (e.g. after some domain event):
      Notifications.notify(user.id, %{title: "Order shipped", body: "...", type: "success", url: ~p"/orders/1"})

      # in a LiveView mount, for the bell badge + the page:
      unread = Notifications.unread_count(@current_user.id)
      list   = Notifications.list_for_user(@current_user.id)
  """
  import Ecto.Query, warn: false
  alias Inventorypro.Repo
  alias Inventorypro.Notifications.Notification

  @doc "Most-recent notifications for a user (newest first)."
  def list_for_user(user_id, limit \\ 50) do
    Repo.all(
      from n in Notification,
        where: n.user_id == ^user_id,
        order_by: [desc: n.inserted_at],
        limit: ^limit
    )
  end

  @doc "Count of unread notifications for a user."
  def unread_count(user_id) do
    Repo.aggregate(
      from(n in Notification, where: n.user_id == ^user_id and is_nil(n.read_at)),
      :count
    )
  end

  @doc "Create a notification for a user. `attrs` needs at least :title."
  def notify(user_id, attrs) do
    %Notification{}
    |> Notification.changeset(Map.put(normalize(attrs), "user_id", user_id))
    |> Repo.insert()
  end

  @doc "Mark a single notification read."
  def mark_read(%Notification{} = notification) do
    notification
    |> Ecto.Changeset.change(read_at: now())
    |> Repo.update()
  end

  @doc "Mark all of a user's notifications read. Returns the count updated."
  def mark_all_read(user_id) do
    {count, _} =
      from(n in Notification, where: n.user_id == ^user_id and is_nil(n.read_at))
      |> Repo.update_all(set: [read_at: now()])

    count
  end

  defp now, do: DateTime.utc_now() |> DateTime.truncate(:second)

  defp normalize(attrs) do
    Map.new(attrs, fn {k, v} -> {to_string(k), v} end)
  end
end
