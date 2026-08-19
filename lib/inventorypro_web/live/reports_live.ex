defmodule InventoryproWeb.ReportsLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Inventory

  @impl true
  def mount(_params, _session, socket), do: {:ok, assign(socket, :report, Inventory.reports())}

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="space-y-6">
        <section class="rounded-3xl bg-[#064e3b] p-6 text-white shadow-2xl shadow-emerald-950/20 sm:p-8">
          <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#bbf7d0]">Reports & analytics</p>
          <h1 class="mt-3 text-4xl font-light tracking-[-1px] sm:text-5xl">Reports that answer the next question.</h1>
          <p class="mt-4 max-w-2xl text-base font-light text-white/70">Inventory valuation, stock risk, supplier coverage, and purchase order throughput stay connected to the operational records behind them.</p>
        </section>

        <section class="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <.report_stat label="Inventory value" value={Inventory.money(@report.inventory_value)} />
          <.report_stat label="Tracked units" value={@report.units} />
          <.report_stat label="Low-stock SKUs" value={@report.low_stock_count} />
          <.report_stat label="Received POs" value={@report.received_count} />
        </section>

        <section class="grid gap-6 lg:grid-cols-[1.2fr_.8fr]">
          <div class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <h2 class="text-2xl font-light tracking-[-0.4px]">Category performance</h2>
            <div class="mt-6 space-y-4">
              <div :if={@report.categories == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-8 text-center text-[#64748d]">No product categories to report yet.</div>
              <div :for={{category, count, units} <- @report.categories} class="rounded-xl border border-[#e3e8ee] p-4">
                <div class="flex justify-between gap-4"><p class="font-medium text-[#0d253d]">{category}</p><span class="text-sm text-[#64748d]">{count} SKUs · {units} units</span></div>
                <div class="mt-3 h-3 overflow-hidden rounded-full bg-[#edf0fb]"><span class="block h-full rounded-full bg-[#16a34a]" style={"width: #{min(units, 100)}%"}></span></div>
              </div>
            </div>
          </div>

          <div class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <h2 class="text-2xl font-light tracking-[-0.4px]">Operations mix</h2>
            <div class="mt-8 grid place-items-center">
              <div class="relative grid size-56 place-items-center rounded-full" style="background: conic-gradient(#16a34a 0 58%, #bbf7d0 58% 76%, #ecfdf5 76% 100%);">
                <div class="grid size-32 place-items-center rounded-full bg-white text-center">
                  <strong class="text-3xl font-light tracking-[-0.5px]">{@report.order_count}</strong>
                  <span class="text-xs text-[#64748d]">purchase orders</span>
                </div>
              </div>
            </div>
            <div class="mt-8 space-y-3 text-sm text-[#64748d]"><p>● Stock valuation and category units</p><p>● Supplier coverage: {@report.supplier_count}</p><p>● Low-stock exposure: {@report.low_stock_count}</p></div>
          </div>
        </section>
      </div>
    </.shell>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true
  defp report_stat(assigns) do
    ~H"""
    <div class="rounded-2xl border border-[#e3e8ee] bg-white p-5 shadow-sm">
      <p class="text-sm text-[#64748d]">{@label}</p>
      <p class="mt-2 text-3xl font-light tracking-[-0.5px] text-[#0d253d]">{@value}</p>
    </div>
    """
  end
end
