defmodule InventoryproWeb.ProductsLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Inventory

  @impl true
  def mount(_params, _session, socket) do
    {:ok, load(socket, %{})}
  end

  @impl true
  def handle_event("filter", params, socket), do: {:noreply, load(socket, params)}

  def handle_event("create_product", %{"product" => attrs}, socket) do
    case Inventory.create_product(attrs) do
      {:ok, _product} -> {:noreply, socket |> put_flash(:info, "Product added and stock tracking started.") |> load(socket.assigns.filters)}
      {:error, _changeset} -> {:noreply, put_flash(socket, :error, "Check the product details and try again.")}
    end
  end

  defp load(socket, filters) do
    socket
    |> assign(:filters, filters)
    |> assign(:products, Inventory.list_products(filters))
    |> assign(:categories, Inventory.list_categories())
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="grid gap-6 xl:grid-cols-[1fr_360px]">
        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <div class="flex flex-wrap items-end justify-between gap-4">
            <div>
              <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#533afd]">Product management</p>
              <h1 class="mt-2 text-4xl font-light tracking-[-0.9px]">Products</h1>
              <p class="mt-2 text-[#64748d]">Search, filter, and monitor SKU-level health.</p>
            </div>
          </div>

          <form phx-change="filter" class="mt-6 grid gap-3 md:grid-cols-[1fr_180px_160px]">
            <input name="q" value={@filters["q"]} placeholder="Search products or SKUs" class="min-h-11 rounded-xl border border-[#e3e8ee] px-4 outline-none focus:border-[#533afd]" />
            <select name="category" class="min-h-11 rounded-xl border border-[#e3e8ee] px-4">
              <option value="">All categories</option>
              <option :for={category <- @categories} value={category} selected={@filters["category"] == category}>{category}</option>
            </select>
            <select name="status" class="min-h-11 rounded-xl border border-[#e3e8ee] px-4">
              <option value="">All status</option>
              <option value="low" selected={@filters["status"] == "low"}>Low stock</option>
              <option value="healthy" selected={@filters["status"] == "healthy"}>Healthy</option>
            </select>
          </form>

          <div class="mt-6 overflow-x-auto">
            <table class="min-w-full text-left text-sm">
              <thead class="text-xs uppercase tracking-[0.12em] text-[#64748d]"><tr><th class="py-3">Product</th><th>SKU</th><th>Category</th><th>Units</th><th>Threshold</th><th>Cost</th><th>Status</th></tr></thead>
              <tbody class="divide-y divide-[#e3e8ee]">
                <tr :if={@products == []}><td colspan="7" class="py-10 text-center text-[#64748d]">No products match this view. Add your first product to begin.</td></tr>
                <tr :for={product <- @products}>
                  <td class="py-4 font-medium text-[#0d253d]">{product.name}</td>
                  <td class="font-mono text-xs text-[#64748d]">{product.sku}</td>
                  <td>{product.category || "—"}</td>
                  <td>{Inventory.total_stock(product)}</td>
                  <td>{product.reorder_threshold}</td>
                  <td>{Inventory.money(product.unit_cost)}</td>
                  <td><span class={["rounded-full px-3 py-1 text-xs font-medium", Inventory.low_stock?(product) && "bg-red-50 text-[#ea2261]" || "bg-emerald-50 text-emerald-700"]}>{if Inventory.low_stock?(product), do: "Low stock", else: "Healthy"}</span></td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>

        <aside class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <h2 class="text-2xl font-light tracking-[-0.4px]">Add product</h2>
          <p class="mt-1 text-sm text-[#64748d]">Creates a product and initial stock record in Main Warehouse.</p>
          <form phx-submit="create_product" class="mt-6 space-y-4">
            <.field name="product[name]" label="Name" placeholder="Bluetooth Scanner" required />
            <.field name="product[sku]" label="SKU" placeholder="SKU-BTS-037" required />
            <.field name="product[category]" label="Category" placeholder="Hardware" />
            <.field name="product[unit_cost]" label="Unit cost" type="number" step="0.01" placeholder="93.17" />
            <.field name="product[quantity]" label="Starting quantity" type="number" placeholder="12" />
            <.field name="product[reorder_threshold]" label="Reorder threshold" type="number" placeholder="48" required />
            <button class="min-h-11 w-full rounded-full bg-[#533afd] px-4 py-2 font-medium text-white hover:bg-[#2e2b8c]">Add product</button>
          </form>
        </aside>
      </div>
    </.shell>
    """
  end

  attr :name, :string, required: true
  attr :label, :string, required: true
  attr :type, :string, default: "text"
  attr :placeholder, :string, default: ""
  attr :step, :string, default: nil
  attr :required, :boolean, default: false
  defp field(assigns) do
    ~H"""
    <label class="block text-sm font-medium text-[#273951]">
      {@label}
      <input name={@name} type={@type} step={@step} placeholder={@placeholder} required={@required} class="mt-1 min-h-11 w-full rounded-xl border border-[#e3e8ee] px-4 outline-none focus:border-[#533afd]" />
    </label>
    """
  end
end
