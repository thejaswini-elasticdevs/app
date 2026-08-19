defmodule InventoryproWeb.StockLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Inventory

  @impl true
  def mount(_params, _session, socket), do: {:ok, load(socket, %{})}

  @impl true
  def handle_event("filter", params, socket), do: {:noreply, load(socket, params)}

  def handle_event("adjust", %{"stock_item_id" => id, "quantity" => quantity}, socket) do
    Inventory.adjust_stock(id, quantity)
    {:noreply, socket |> put_flash(:info, "Stock count updated.") |> load(socket.assigns.filters)}
  end

  defp load(socket, filters) do
    socket
    |> assign(:filters, filters)
    |> assign(:items, Inventory.list_stock_items(filters))
    |> assign(:alerts, Inventory.list_alerts())
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="space-y-6">
        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <div class="flex flex-wrap items-end justify-between gap-4">
            <div>
              <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#16a34a]">Stock level tracking</p>
              <h1 class="mt-2 text-4xl font-light tracking-[-0.9px]">Stock matrix</h1>
              <p class="mt-2 text-[#64748d]">Update counts, search by product or warehouse, and catch reorder risks.</p>
            </div>
            <form phx-change="filter" class="w-full sm:w-80">
              <input name="q" value={@filters["q"]} placeholder="Search stock" class="min-h-11 w-full rounded-xl border border-[#e3e8ee] px-4 outline-none focus:border-[#533afd]" />
            </form>
          </div>

          <div class="mt-6 overflow-x-auto">
            <table class="min-w-full text-left text-sm">
              <thead class="text-xs uppercase tracking-[0.12em] text-[#64748d]"><tr><th class="py-3">Product</th><th>Warehouse</th><th>Quantity</th><th>Threshold</th><th>Status</th><th>Update</th></tr></thead>
              <tbody class="divide-y divide-[#e3e8ee]">
                <tr :if={@items == []}><td colspan="6" class="py-10 text-center text-[#64748d]">No stock records yet. Add products to start tracking inventory.</td></tr>
                <tr :for={item <- @items}>
                  <td class="py-4"><p class="font-medium text-[#0d253d]">{item.product.name}</p><p class="font-mono text-xs text-[#64748d]">{item.product.sku}</p></td>
                  <td>{item.warehouse.name}</td>
                  <td class="text-2xl font-light tracking-[-0.4px]">{item.quantity}</td>
                  <td>{item.threshold_override || item.product.reorder_threshold}</td>
                  <td><span class={["rounded-full px-3 py-1 text-xs font-medium", item.quantity <= (item.threshold_override || item.product.reorder_threshold) && "bg-red-50 text-[#ea2261]" || "bg-emerald-50 text-emerald-700"]}>{if item.quantity <= (item.threshold_override || item.product.reorder_threshold), do: "Low", else: "Healthy"}</span></td>
                  <td>
                    <form phx-submit="adjust" class="flex min-w-44 gap-2">
                      <input type="hidden" name="stock_item_id" value={item.id} />
                      <input type="number" name="quantity" value={item.quantity} min="0" class="min-h-10 w-24 rounded-xl border border-[#e3e8ee] px-3" />
                      <button class="rounded-full bg-[#064e3b] px-3 py-2 text-sm text-white">Save</button>
                    </form>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>

        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <h2 class="text-2xl font-light tracking-[-0.4px]">Low-stock alert feed</h2>
          <div class="mt-4 grid gap-3 lg:grid-cols-2">
            <div :if={@alerts == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-6 text-center text-[#64748d] lg:col-span-2">No alerts yet.</div>
            <article :for={alert <- @alerts} class="rounded-xl border border-[#e3e8ee] p-4">
              <div class="flex items-center justify-between gap-3">
                <p class="font-medium text-[#0d253d]">{alert.product.name}</p>
                <span class="rounded-full bg-red-50 px-3 py-1 text-xs font-medium text-[#ea2261]">{alert.status}</span>
              </div>
              <p class="mt-1 text-sm text-[#64748d]">{alert.message}</p>
            </article>
          </div>
        </section>
      </div>
    </.shell>
    """
  end
end
