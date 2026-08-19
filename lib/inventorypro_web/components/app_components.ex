defmodule InventoryproWeb.AppComponents do
  @moduledoc "Authenticated InventoryPro app chrome."
  use Phoenix.Component
  use InventoryproWeb, :verified_routes

  import InventoryproWeb.CoreComponents, only: [flash_group: 1, icon: 1]

  attr :current_user, :map, default: nil
  attr :flash, :map, default: %{}
  attr :title, :string, default: "InventoryPro"
  slot :inner_block, required: true

  def shell(assigns) do
    ~H"""
    <div class="min-h-screen bg-[#f6f9fc] text-[#0d253d]" style="font-family: var(--font-brand);">
      <.flash_group flash={@flash} />
      <header class="sticky top-0 z-30 border-b border-[#e3e8ee]/90 bg-white/90 backdrop-blur-xl">
        <div class="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-3 sm:px-6">
          <a href={~p"/dashboard"} class="flex items-center gap-3">
            <span class="grid size-9 place-items-center rounded-xl bg-[#16a34a] text-sm font-bold text-white shadow-lg shadow-emerald-500/20">IP</span>
            <span class="hidden text-lg font-medium tracking-[-0.2px] text-[#0d253d] sm:block">{@title}</span>
          </a>

          <nav class="hidden items-center gap-1 overflow-x-auto rounded-full border border-[#e3e8ee] bg-[#f6f9fc] p-1 text-sm font-medium text-[#64748d] lg:flex">
            <.nav_item href={~p"/dashboard"} icon="hero-squares-2x2">Dashboard</.nav_item>
            <.nav_item href={~p"/products"} icon="hero-cube">Products</.nav_item>
            <.nav_item href={~p"/stock"} icon="hero-chart-bar-square">Stock</.nav_item>
            <.nav_item href={~p"/suppliers"} icon="hero-truck">Suppliers</.nav_item>
            <.nav_item href={~p"/purchase-orders"} icon="hero-clipboard-document-list">Orders</.nav_item>
            <.nav_item href={~p"/reports"} icon="hero-presentation-chart-line">Reports</.nav_item>
          </nav>

          <div :if={@current_user} class="flex items-center gap-2">
            <.link href={~p"/notifications"} class="grid size-10 place-items-center rounded-full border border-[#e3e8ee] bg-white text-[#64748d] hover:text-[#533afd]" title="Notifications">
              <.icon name="hero-bell" class="size-5" />
            </.link>
            <.link href={~p"/users/settings"} class="hidden rounded-full border border-[#e3e8ee] bg-white px-3 py-2 text-sm text-[#273951] sm:inline-flex">
              {@current_user.name || @current_user.email}
            </.link>
            <.link href={~p"/users/log-out"} method="delete" class="grid size-10 place-items-center rounded-full bg-[#064e3b] text-white" title="Log out">
              <.icon name="hero-arrow-right-on-rectangle" class="size-5" />
            </.link>
          </div>
        </div>
        <nav class="flex gap-2 overflow-x-auto border-t border-[#e3e8ee] px-4 py-2 text-sm text-[#64748d] lg:hidden">
          <.mobile_nav href={~p"/dashboard"}>Dashboard</.mobile_nav>
          <.mobile_nav href={~p"/products"}>Products</.mobile_nav>
          <.mobile_nav href={~p"/stock"}>Stock</.mobile_nav>
          <.mobile_nav href={~p"/suppliers"}>Suppliers</.mobile_nav>
          <.mobile_nav href={~p"/purchase-orders"}>Orders</.mobile_nav>
          <.mobile_nav href={~p"/reports"}>Reports</.mobile_nav>
        </nav>
      </header>

      <main class="mx-auto max-w-7xl px-4 py-8 sm:px-6">
        {render_slot(@inner_block)}
      </main>
    </div>
    """
  end

  attr :href, :string, required: true
  attr :icon, :string, required: true
  slot :inner_block, required: true
  defp nav_item(assigns) do
    ~H"""
    <.link href={@href} class="inline-flex items-center gap-2 rounded-full px-3 py-2 transition hover:bg-white hover:text-[#533afd] hover:shadow-sm">
      <.icon name={@icon} class="size-4" />
      {render_slot(@inner_block)}
    </.link>
    """
  end

  attr :href, :string, required: true
  slot :inner_block, required: true
  defp mobile_nav(assigns) do
    ~H"""
    <.link href={@href} class="shrink-0 rounded-full border border-[#e3e8ee] bg-white px-3 py-2">{render_slot(@inner_block)}</.link>
    """
  end
end
