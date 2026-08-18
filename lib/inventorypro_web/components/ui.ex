defmodule InventoryproWeb.UI do
  @moduledoc """
  Pre-embedded (dormant) UI kit — the presentational components nearly every app
  rebuilds: stat cards, a styled data table (with a built-in empty state), status
  badges, empty states, a search bar, a modal, a page header, pure-CSS/SVG bar +
  donut charts (no JS, no deps), and a notification bell. Imported globally (see
  `InventoryproWeb.html_helpers/0`), so they're available as `<.stat>`, `<.data_table>`,
  `<.badge>`, `<.empty_state>`, `<.search_bar>`, `<.modal>`, `<.page_header>`,
  `<.bar_chart>`, `<.donut_chart>`, `<.notification_bell>` in any template — no
  import needed. All styled with the `.app-*` design system + Tailwind; restyle to
  taste. Just USE them — don't hand-roll equivalents.
  """
  use Phoenix.Component

  import InventoryproWeb.CoreComponents, only: [icon: 1]

  @doc "A dashboard stat tile."
  attr :label, :string, required: true
  attr :value, :any, required: true
  attr :hint, :string, default: nil
  attr :class, :string, default: nil
  slot :icon

  def stat(assigns) do
    ~H"""
    <div class={["app-card p-5", @class]}>
      <div class="flex items-center justify-between gap-2">
        <p class="text-sm font-medium text-current/60">{@label}</p>
        <span :if={@icon != []} class="text-current/40">{render_slot(@icon)}</span>
      </div>
      <p class="mt-2 text-3xl font-bold tracking-tight">{@value}</p>
      <p :if={@hint} class="mt-1 text-xs text-current/50">{@hint}</p>
    </div>
    """
  end

  @doc "A coloured status pill."
  attr :variant, :string, default: "neutral", values: ~w(neutral success warning danger info)
  attr :class, :string, default: nil
  slot :inner_block, required: true

  def badge(assigns) do
    ~H"""
    <span class={[
      "inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold",
      badge_variant(@variant),
      @class
    ]}>
      {render_slot(@inner_block)}
    </span>
    """
  end

  defp badge_variant("success"), do: "bg-green-100 text-green-700"
  defp badge_variant("warning"), do: "bg-amber-100 text-amber-700"
  defp badge_variant("danger"), do: "bg-red-100 text-red-700"
  defp badge_variant("info"), do: "bg-blue-100 text-blue-700"
  defp badge_variant(_), do: "bg-slate-100 text-slate-700"

  @doc "A centered empty state for zero-data lists/pages."
  attr :icon, :string, default: "hero-inbox"
  attr :title, :string, required: true
  attr :description, :string, default: nil
  slot :actions

  def empty_state(assigns) do
    ~H"""
    <div class="app-card p-12 text-center">
      <.icon name={@icon} class="mx-auto size-10 text-current/30" />
      <h3 class="mt-3 text-base font-semibold">{@title}</h3>
      <p :if={@description} class="mt-1 text-sm text-current/60">{@description}</p>
      <div :if={@actions != []} class="mt-4">{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc """
  A styled, card-wrapped table that renders an empty state automatically when
  `rows` is empty. Each `:col` slot receives the row.

      <.data_table rows={@products} empty_message="No products yet.">
        <:col :let={p} label="Name">{p.name}</:col>
        <:col :let={p} label="Price">{Fmt.money(p.price)}</:col>
      </.data_table>
  """
  attr :rows, :list, required: true
  attr :empty_icon, :string, default: "hero-inbox"
  attr :empty_message, :string, default: "Nothing here yet."

  slot :col, required: true do
    attr :label, :string
    attr :class, :string
  end

  def data_table(assigns) do
    ~H"""
    <.empty_state :if={@rows == []} icon={@empty_icon} title={@empty_message} />
    <div :if={@rows != []} class="overflow-hidden rounded-xl border border-current/10 bg-white">
      <table class="min-w-full divide-y divide-slate-200 text-sm">
        <thead class="bg-slate-50 text-left text-xs font-semibold uppercase tracking-wide text-slate-500">
          <tr>
            <th :for={col <- @col} class={["px-4 py-3", Map.get(col, :class)]}>{col[:label]}</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-100">
          <tr :for={row <- @rows} class="hover:bg-slate-50/60">
            <td :for={col <- @col} class={["px-4 py-3", Map.get(col, :class)]}>
              {render_slot(col, row)}
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  @doc """
  A search input. Fires `phx-change`/`phx-submit` (default event "search") with a
  `q` param — pair it with `<App>.Paginate.search/3` in your handle_event.
  """
  attr :value, :string, default: ""
  attr :placeholder, :string, default: "Search…"
  attr :event, :string, default: "search"
  attr :name, :string, default: "q"
  attr :class, :string, default: nil

  def search_bar(assigns) do
    ~H"""
    <form phx-change={@event} phx-submit={@event} class={["relative max-w-sm", @class]}>
      <.icon
        name="hero-magnifying-glass"
        class="pointer-events-none absolute left-3 top-1/2 size-5 -translate-y-1/2 text-current/40"
      />
      <input
        type="search"
        name={@name}
        value={@value}
        placeholder={@placeholder}
        autocomplete="off"
        phx-debounce="300"
        class="app-input !pl-10"
      />
    </form>
    """
  end

  @doc """
  A simple controlled modal. Render it with `show={@open}` and toggle that assign;
  `on_cancel` is the phx event fired by the backdrop / close button.

      <.modal :if={@editing} id="edit" show on_cancel="close_edit"> …form… </.modal>
  """
  attr :id, :string, required: true
  attr :show, :boolean, default: false
  attr :on_cancel, :string, default: nil
  slot :inner_block, required: true

  def modal(assigns) do
    ~H"""
    <div :if={@show} id={@id} class="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div
        class="absolute inset-0 bg-slate-900/40"
        phx-click={@on_cancel}
        aria-hidden="true"
      >
      </div>
      <div class="app-card relative z-10 max-h-[85vh] w-full max-w-lg overflow-y-auto p-6 shadow-xl">
        <button
          :if={@on_cancel}
          type="button"
          phx-click={@on_cancel}
          class="absolute right-4 top-4 text-current/40 hover:text-current/70"
          aria-label="Close"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </button>
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  @doc "A page title block with optional subtitle + actions (for dashboards/sections)."
  attr :title, :string, required: true
  attr :subtitle, :string, default: nil
  slot :actions

  def page_header(assigns) do
    ~H"""
    <div class="mb-6 flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 class="text-2xl font-bold tracking-tight">{@title}</h1>
        <p :if={@subtitle} class="mt-1 text-sm text-current/60">{@subtitle}</p>
      </div>
      <div :if={@actions != []} class="flex items-center gap-2">{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc """
  A pure-CSS horizontal bar chart (no JS, no deps). `data` is a list of
  `%{label: "...", value: number}`. Bars are sized relative to the max value.
  """
  attr :data, :list, required: true
  attr :class, :string, default: nil

  def bar_chart(assigns) do
    assigns = assign(assigns, :max, Enum.max([1 | Enum.map(assigns.data, &(&1.value || 0))]))

    ~H"""
    <div class={["space-y-3", @class]}>
      <div :for={d <- @data} class="flex items-center gap-3">
        <span class="w-28 shrink-0 truncate text-sm text-current/70">{d.label}</span>
        <div class="h-2.5 flex-1 overflow-hidden rounded-full bg-current/10">
          <div class="h-full rounded-full bg-slate-900" style={"width:#{pct(d.value, @max)}%"}></div>
        </div>
        <span class="w-12 shrink-0 text-right text-sm font-medium tabular-nums">{d.value}</span>
      </div>
    </div>
    """
  end

  @doc """
  A pure-SVG donut showing a single 0–100 percentage (no JS, no deps). `value` is
  a percentage; `label` is shown under the number.
  """
  attr :value, :any, required: true
  attr :label, :string, default: nil
  attr :class, :string, default: nil

  def donut_chart(assigns) do
    assigns = assign(assigns, :v, clamp_pct(assigns.value))

    ~H"""
    <div class={["relative inline-flex items-center justify-center", @class]}>
      <svg viewBox="0 0 36 36" class="size-28 -rotate-90">
        <circle cx="18" cy="18" r="15.915" fill="none" class="stroke-current/10" stroke-width="3.5" />
        <circle
          cx="18"
          cy="18"
          r="15.915"
          fill="none"
          class="stroke-slate-900"
          stroke-width="3.5"
          stroke-linecap="round"
          stroke-dasharray={"#{@v} 100"}
        />
      </svg>
      <div class="absolute text-center">
        <span class="text-xl font-bold">{@v}%</span>
        <p :if={@label} class="text-xs text-current/60">{@label}</p>
      </div>
    </div>
    """
  end

  @doc """
  A notification bell with an unread badge. `unread` is the count (parent
  computes it); links to the notifications page. Drop it in your nav/shell.
  """
  attr :unread, :integer, default: 0
  attr :href, :string, default: "/notifications"

  def notification_bell(assigns) do
    ~H"""
    <.link
      navigate={@href}
      class="relative rounded-lg p-2 text-current/60 hover:bg-current/5"
      title="Notifications"
    >
      <.icon name="hero-bell" class="size-5" />
      <span
        :if={@unread > 0}
        class="absolute -right-0.5 -top-0.5 flex min-w-4 items-center justify-center rounded-full bg-red-500 px-1 text-[10px] font-bold text-white"
      >
        {min(@unread, 99)}
      </span>
    </.link>
    """
  end

  defp pct(v, max) when is_number(v) and is_number(max) and max > 0, do: round(v / max * 100)
  defp pct(_, _), do: 0

  defp clamp_pct(v) when is_number(v), do: v |> max(0) |> min(100) |> round()
  defp clamp_pct(_), do: 0
end
