defmodule InventoryproWeb.PurchaseOrdersLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Inventory

  @impl true
  def mount(_params, _session, socket), do: {:ok, load(socket)}

  @impl true
  def handle_event("create_po", %{"po" => attrs}, socket) do
    case Inventory.create_purchase_order(attrs, socket.assigns.current_user) do
      {:ok, _po} -> {:noreply, socket |> put_flash(:info, "Purchase order drafted.") |> load()}
      {:error, _changeset} -> {:noreply, put_flash(socket, :error, "Choose a supplier, product, quantity, and cost.")}
    end
  end

  def handle_event("status", %{"id" => id, "status" => status}, socket) do
    Inventory.update_purchase_order_status(id, status)
    {:noreply, load(socket)}
  end

  def handle_event("receive", %{"id" => id}, socket) do
    case Inventory.receive_purchase_order(id) do
      {:error, :cancelled} -> {:noreply, put_flash(socket, :error, "Cancelled orders cannot be received.")}
      _ -> {:noreply, socket |> put_flash(:info, "Purchase order received and stock updated.") |> load()}
    end
  end

  defp load(socket) do
    socket
    |> assign(:orders, Inventory.list_purchase_orders())
    |> assign(:suppliers, Inventory.list_suppliers())
    |> assign(:products, Inventory.list_products(%{}))
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="grid gap-6 xl:grid-cols-[1fr_380px]">
        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#533afd]">Purchase order system</p>
          <h1 class="mt-2 text-4xl font-light tracking-[-0.9px]">Purchase orders</h1>
          <p class="mt-2 text-[#64748d]">Move from reorder signal to received stock without losing the supplier thread.</p>
          <div class="mt-6 space-y-4">
            <div :if={@orders == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-8 text-center text-[#64748d]">No purchase orders yet.</div>
            <article :for={po <- @orders} class="rounded-2xl border border-[#e3e8ee] bg-[#f6f9fc] p-5">
              <div class="flex flex-wrap items-start justify-between gap-4">
                <div>
                  <h2 class="text-xl font-light tracking-[-0.3px] text-[#0d253d]">{po.po_number}</h2>
                  <p class="mt-1 text-sm text-[#64748d]">{po.supplier && po.supplier.name} · expected {po.expected_on || "not set"}</p>
                </div>
                <span class="rounded-full bg-white px-3 py-1 text-xs font-medium text-[#4434d4]">{String.replace(po.status, "_", " ")}</span>
              </div>
              <div class="mt-4 divide-y divide-[#e3e8ee] rounded-xl bg-white px-4">
                <p :for={item <- po.items} class="grid grid-cols-[1fr_auto_auto] gap-3 py-3 text-sm"><span>{item.product && item.product.name}</span><b>{item.quantity_ordered} units</b><em class="not-italic text-[#64748d]">{Inventory.money(item.unit_cost)}</em></p>
              </div>
              <div class="mt-4 flex flex-wrap gap-2">
                <button :if={po.status == "draft"} phx-click="status" phx-value-id={po.id} phx-value-status="ordered" class="rounded-full bg-[#533afd] px-4 py-2 text-sm font-medium text-white">Mark ordered</button>
                <button :if={po.status in ["draft", "ordered"]} phx-click="status" phx-value-id={po.id} phx-value-status="cancelled" class="rounded-full border border-[#e3e8ee] bg-white px-4 py-2 text-sm">Cancel</button>
                <button :if={po.status == "ordered"} phx-click="receive" phx-value-id={po.id} class="rounded-full bg-[#1c1e54] px-4 py-2 text-sm font-medium text-white">Receive stock</button>
              </div>
            </article>
          </div>
        </section>

        <aside class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <h2 class="text-2xl font-light tracking-[-0.4px]">Draft PO</h2>
          <p class="mt-1 text-sm text-[#64748d]">Create one-line purchase orders from product and supplier data.</p>
          <div :if={@suppliers == [] or @products == []} class="mt-5 rounded-xl border border-dashed border-[#e3e8ee] bg-[#f6f9fc] p-4 text-sm text-[#64748d]">Add at least one supplier and one product before drafting a purchase order.</div>
          <form :if={@suppliers != [] and @products != []} phx-submit="create_po" class="mt-6 space-y-4">
            <label class="block text-sm font-medium">Supplier<select name="po[supplier_id]" class="mt-1 min-h-11 w-full rounded-xl border border-[#e3e8ee] px-4"><option :for={supplier <- @suppliers} value={supplier.id}>{supplier.name}</option></select></label>
            <label class="block text-sm font-medium">Product<select name="po[product_id]" class="mt-1 min-h-11 w-full rounded-xl border border-[#e3e8ee] px-4"><option :for={product <- @products} value={product.id}>{product.name} · {product.sku}</option></select></label>
            <.field name="po[quantity_ordered]" label="Quantity" type="number" placeholder="72" required />
            <.field name="po[unit_cost]" label="Unit cost" type="number" step="0.01" placeholder="93.17" required />
            <.field name="po[expected_on]" label="Expected date" type="date" />
            <label class="block text-sm font-medium">Notes<textarea name="po[notes]" class="mt-1 min-h-24 w-full rounded-xl border border-[#e3e8ee] px-4 py-3" placeholder="Supplier confirmed partial shipment."></textarea></label>
            <button class="min-h-11 w-full rounded-full bg-[#533afd] px-4 py-2 font-medium text-white hover:bg-[#2e2b8c]">Create purchase order</button>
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
