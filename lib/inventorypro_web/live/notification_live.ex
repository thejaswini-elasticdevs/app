defmodule InventoryproWeb.NotificationLive do
  @moduledoc "In-app notifications page."
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Notifications

  @impl true
  def mount(_params, _session, socket), do: {:ok, load(socket)}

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

  defp load(socket), do: assign(socket, :notifications, Notifications.list_for_user(socket.assigns.current_user.id))

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="mx-auto max-w-3xl space-y-6">
        <section class="rounded-3xl bg-[#1c1e54] p-6 text-white sm:p-8">
          <div class="flex flex-wrap items-end justify-between gap-4">
            <div>
              <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#b9b9f9]">Notifications</p>
              <h1 class="mt-3 text-4xl font-light tracking-[-0.9px]">Operations feed</h1>
              <p class="mt-3 text-white/70">Low-stock alerts, order approvals, and supplier events appear here.</p>
            </div>
            <button type="button" phx-click="read_all" class="rounded-full bg-white px-4 py-2 text-sm font-medium text-[#533afd]">Mark all read</button>
          </div>
        </section>

        <div :if={@notifications == []} class="rounded-2xl border border-dashed border-[#e3e8ee] bg-white p-10 text-center text-[#64748d]">You're all caught up.</div>
        <ul :if={@notifications != []} class="space-y-3">
          <li :for={n <- @notifications} class={["rounded-2xl border bg-white p-5 shadow-sm", is_nil(n.read_at) && "border-l-4 border-l-[#533afd] border-[#e3e8ee]" || "border-[#e3e8ee]"]}>
            <div class="flex items-start justify-between gap-4">
              <div>
                <p class="font-medium text-[#0d253d]">{n.title}</p>
                <p :if={n.body} class="mt-1 text-sm text-[#64748d]">{n.body}</p>
                <p class="mt-2 text-xs text-[#64748d]">{InventoryproWeb.Fmt.relative(n.inserted_at)}</p>
              </div>
              <button :if={is_nil(n.read_at)} type="button" phx-click="read" phx-value-id={n.id} class="shrink-0 rounded-full bg-[#f6f9fc] px-3 py-1 text-xs font-medium text-[#533afd]">Mark read</button>
            </div>
          </li>
        </ul>
      </div>
    </.shell>
    """
  end
end
