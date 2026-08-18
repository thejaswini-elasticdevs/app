defmodule InventoryproWeb.NotificationLive do
  @moduledoc """
  Pre-embedded (dormant) notifications page at /notifications (auth-required).
  Lists a user's in-app notifications and lets them mark items read. Works out of
  the box; restyle on activation. Pair with `<.notification_bell>` in your nav
  and `Notifications.notify/2` from your own events. Do NOT regenerate the backend.
  """
  use InventoryproWeb, :live_view

  alias Inventorypro.Notifications

  @impl true
  def mount(_params, _session, socket) do
    {:ok, load(socket)}
  end

  @impl true
  def handle_event("read", %{"id" => id}, socket) do
    with %{} = n <- Enum.find(socket.assigns.notifications, &(&1.id == id)) do
      Notifications.mark_read(n)
    end

    {:noreply, load(socket)}
  end

  @impl true
  def handle_event("read_all", _params, socket) do
    Notifications.mark_all_read(socket.assigns.current_user.id)
    {:noreply, load(socket)}
  end

  defp load(socket) do
    assign(
      socket,
      :notifications,
      Notifications.list_for_user(socket.assigns.current_user.id)
    )
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-2xl px-4 py-10">
      <.page_header title="Notifications">
        <:actions>
          <button type="button" phx-click="read_all" class="app-btn app-btn-soft">
            Mark all read
          </button>
        </:actions>
      </.page_header>

      <.empty_state
        :if={@notifications == []}
        icon="hero-bell"
        title="No notifications yet"
        description="You're all caught up."
      />

      <ul :if={@notifications != []} class="space-y-2">
        <li
          :for={n <- @notifications}
          class={[
            "app-card flex items-start gap-3 p-4",
            is_nil(n.read_at) && "border-l-4 border-l-slate-900"
          ]}
        >
          <div class="flex-1">
            <div class="flex items-center gap-2">
              <p class="font-semibold">{n.title}</p>
              <.badge :if={is_nil(n.read_at)} variant="info">New</.badge>
            </div>
            <p :if={n.body} class="mt-0.5 text-sm text-current/70">{n.body}</p>
            <p class="mt-1 text-xs text-current/50">{Fmt.relative(n.inserted_at)}</p>
          </div>
          <button
            :if={is_nil(n.read_at)}
            type="button"
            phx-click="read"
            phx-value-id={n.id}
            class="shrink-0 text-xs font-semibold text-slate-500 hover:underline"
          >
            Mark read
          </button>
        </li>
      </ul>
    </div>
    """
  end
end
