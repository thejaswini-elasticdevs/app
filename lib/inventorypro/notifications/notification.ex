defmodule Inventorypro.Notifications.Notification do
  @moduledoc """
  A single in-app notification for a user.

  PRE-EMBEDDED (dormant) feature: ships working in the golden template but is not
  surfaced until an app activates it. `type` is a free-form tag ("info",
  "success", etc.) you can map to a `<.badge>` variant; `url` is an optional
  link to open when the notification is clicked; `read_at` is nil until read.
  """
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "notifications" do
    field :title, :string
    field :body, :string
    field :type, :string, default: "info"
    field :url, :string
    field :read_at, :utc_datetime

    belongs_to :user, Inventorypro.Accounts.User

    timestamps(type: :utc_datetime)
  end

  def changeset(notification, attrs) do
    notification
    |> cast(attrs, [:title, :body, :type, :url, :read_at, :user_id])
    |> validate_required([:title, :user_id])
  end
end
