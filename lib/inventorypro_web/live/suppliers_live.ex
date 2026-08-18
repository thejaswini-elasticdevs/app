defmodule InventoryproWeb.SuppliersLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.Inventory

  @impl true
  def mount(_params, _session, socket), do: {:ok, load(socket)}

  @impl true
  def handle_event("create_supplier", %{"supplier" => attrs}, socket) do
    case Inventory.create_supplier(attrs) do
      {:ok, _supplier} -> {:noreply, socket |> put_flash(:info, "Supplier added.") |> load()}
      {:error, _changeset} -> {:noreply, put_flash(socket, :error, "Supplier name is required and must be unique.")}
    end
  end

  defp load(socket), do: assign(socket, :suppliers, Inventory.list_suppliers())

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="grid gap-6 xl:grid-cols-[1fr_360px]">
        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#533afd]">Supplier management</p>
          <h1 class="mt-2 text-4xl font-light tracking-[-0.9px]">Suppliers</h1>
          <p class="mt-2 text-[#64748d]">Keep contact details, lead times, and purchase order volume attached to each supplier.</p>
          <div class="mt-6 grid gap-4 md:grid-cols-2">
            <div :if={@suppliers == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-8 text-center text-[#64748d] md:col-span-2">No suppliers yet.</div>
            <article :for={supplier <- @suppliers} class="rounded-2xl border border-[#e3e8ee] bg-[#f6f9fc] p-5">
              <div class="flex items-start justify-between gap-4">
                <div>
                  <h2 class="text-xl font-light tracking-[-0.3px] text-[#0d253d]">{supplier.name}</h2>
                  <p class="mt-1 text-sm text-[#64748d]">{supplier.email || "No email"}</p>
                </div>
                <span class="rounded-full bg-white px-3 py-1 text-xs text-[#64748d]">{length(supplier.purchase_orders)} POs</span>
              </div>
              <dl class="mt-5 grid grid-cols-2 gap-3 text-sm">
                <div class="rounded-xl bg-white p-3"><dt class="text-[#64748d]">Phone</dt><dd class="mt-1 text-[#0d253d]">{supplier.phone || "—"}</dd></div>
                <div class="rounded-xl bg-white p-3"><dt class="text-[#64748d]">Lead time</dt><dd class="mt-1 text-[#0d253d]">{supplier.lead_time_days || 0} days</dd></div>
              </dl>
            </article>
          </div>
        </section>

        <aside class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <h2 class="text-2xl font-light tracking-[-0.4px]">Add supplier</h2>
          <form phx-submit="create_supplier" class="mt-6 space-y-4">
            <.field name="supplier[name]" label="Name" placeholder="Northline Supply Co." required />
            <.field name="supplier[email]" label="Email" type="email" placeholder="orders@northline.example" />
            <.field name="supplier[phone]" label="Phone" placeholder="+1 555 0184" />
            <.field name="supplier[lead_time_days]" label="Lead time days" type="number" placeholder="7" />
            <button class="min-h-11 w-full rounded-full bg-[#533afd] px-4 py-2 font-medium text-white hover:bg-[#2e2b8c]">Add supplier</button>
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
  attr :required, :boolean, default: false
  defp field(assigns) do
    ~H"""
    <label class="block text-sm font-medium text-[#273951]">
      {@label}
      <input name={@name} type={@type} placeholder={@placeholder} required={@required} class="mt-1 min-h-11 w-full rounded-xl border border-[#e3e8ee] px-4 outline-none focus:border-[#533afd]" />
    </label>
    """
  end
end
