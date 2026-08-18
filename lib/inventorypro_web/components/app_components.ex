defmodule InventoryproWeb.AppComponents do
  @moduledoc """
  Pre-embedded (dormant) authenticated app chrome: a `shell/1` with a sticky
  header, role-aware nav, a `@current_user` menu (settings + log out), flash, and
  a content slot. Ships styled with the `.app-*` design system and compiles, but
  nothing uses it until an app activates it. To ACTIVATE: wrap your authenticated
  pages in `<AppComponents.shell current_user={@current_user} flash={@flash}>`,
  fill the `:nav` slot with `<.link>`s to your routes, and restyle to taste. Do
  NOT regenerate it.
  """
  use Phoenix.Component
  use InventoryproWeb, :verified_routes

  import InventoryproWeb.CoreComponents, only: [icon: 1, flash_group: 1]

  attr :current_user, :map, default: nil
  attr :flash, :map, default: %{}
  attr :title, :string, default: "App"
  slot :nav, doc: "nav links for the header — provide a <.link> per destination"
  slot :inner_block, required: true

  def shell(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50">
      <.flash_group flash={@flash} />
      <header class="sticky top-0 z-20 border-b border-slate-200 bg-white">
        <div class="mx-auto flex max-w-7xl items-center justify-between px-4 py-3 sm:px-6">
          <div class="flex items-center gap-8">
            <a href={~p"/"} class="flex items-center gap-2">
              <span class="flex size-8 items-center justify-center rounded-lg bg-slate-900 text-white">
                <.icon name="hero-bolt-solid" class="size-5" />
              </span>
              <span class="text-lg font-bold tracking-tight text-slate-900">{@title}</span>
            </a>
            <nav class="hidden items-center gap-1 md:flex">{render_slot(@nav)}</nav>
          </div>

          <div :if={@current_user} class="flex items-center gap-3">
            <span class="hidden text-sm text-slate-600 sm:block">{@current_user.email}</span>
            <.link
              href={~p"/users/settings"}
              class="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
              title="Settings"
            >
              <.icon name="hero-cog-6-tooth" class="size-5" />
            </.link>
            <.link
              href={~p"/users/log-out"}
              method="delete"
              class="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
              title="Log out"
            >
              <.icon name="hero-arrow-right-on-rectangle" class="size-5" />
            </.link>
          </div>

          <div :if={!@current_user} class="flex items-center gap-3 text-sm">
            <.link href={~p"/users/log-in"} class="font-semibold text-slate-700">Log in</.link>
            <.link href={~p"/users/register"} class="app-btn app-btn-primary">Get started</.link>
          </div>
        </div>
      </header>

      <main class="mx-auto max-w-7xl px-4 py-8 sm:px-6">{render_slot(@inner_block)}</main>
    </div>
    """
  end
end
