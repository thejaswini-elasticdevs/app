defmodule InventoryproWeb.DashboardLive do
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
  alias Inventorypro.{Accounts, Inventory}

  @impl true
  def mount(_params, _session, socket) do
    {:ok, load(socket)}
  end

  @impl true
  def handle_event("update_role", %{"user_id" => id, "role" => role}, socket) do
    if socket.assigns.current_user.role == "admin" do
      Accounts.get_user!(id) |> Accounts.admin_update_user(%{"role" => role})
    end

    {:noreply, load(socket) |> put_flash(:info, "Role updated.")}
  end

  defp load(socket) do
    socket
    |> assign(:summary, Inventory.dashboard_summary())
    |> assign(:users, Accounts.list_users())
  end

  defp role_label("warehouse_staff"), do: "Warehouse Staff"
  defp role_label(role), do: role |> to_string() |> String.capitalize()

  @impl true
  def render(assigns) do
    ~H"""
    <.shell current_user={@current_user} flash={@flash}>
      <div class="space-y-8">
        <section class="overflow-hidden rounded-3xl bg-[#064e3b] p-6 text-white shadow-2xl shadow-emerald-950/20 sm:p-8">
          <div class="grid gap-6 lg:grid-cols-[1.2fr_.8fr] lg:items-end">
            <div>
              <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#bbf7d0]">Admin dashboard</p>
              <h1 class="mt-3 text-4xl font-light tracking-[-1px] sm:text-5xl">Inventory command center</h1>
              <p class="mt-4 max-w-2xl text-base font-light text-white/70">Monitor stock health, active purchase orders, low-stock alerts, suppliers, and role access from one operational surface.</p>
            </div>
            <div class="rounded-2xl border border-white/10 bg-white/10 p-4 backdrop-blur">
              <p class="text-sm text-white/60">Signed in as</p>
              <p class="mt-1 font-medium">{@current_user.name || @current_user.email}</p>
              <span class="mt-3 inline-flex rounded-full bg-[#16a34a] px-3 py-1 text-xs font-medium">{role_label(@current_user.role)}</span>
            </div>
          </div>
        </section>

        <section class="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
          <.metric label="Products" value={@summary.product_count} />
          <.metric label="Total units" value={@summary.total_units} />
          <.metric label="Low stock" value={@summary.low_stock_count} warning />
          <.metric label="Suppliers" value={@summary.supplier_count} />
          <.metric label="Active POs" value={@summary.active_order_count} />
        </section>

        <div class="grid gap-6 xl:grid-cols-[1.1fr_.9fr]">
          <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <div class="flex items-center justify-between gap-4">
              <div>
                <h2 class="text-2xl font-light tracking-[-0.4px]">Low-stock alerts</h2>
                <p class="mt-1 text-sm text-[#64748d]">Items at or below reorder threshold.</p>
              </div>
              <.link href={~p"/stock"} class="rounded-full bg-[#533afd] px-4 py-2 text-sm font-medium text-white">Review stock</.link>
            </div>
            <div class="mt-5 space-y-3">
              <div :if={@summary.low_products == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-6 text-center text-[#64748d]">No low-stock items yet. Add products to begin tracking thresholds.</div>
              <article :for={product <- @summary.low_products} class="flex items-center justify-between gap-4 rounded-xl border border-[#e3e8ee] bg-[#f6f9fc] p-4">
                <div>
                  <p class="font-medium text-[#0d253d]">{product.name}</p>
                  <p class="text-sm text-[#64748d]">{product.sku} · threshold {product.reorder_threshold}</p>
                </div>
                <span class="rounded-full bg-red-50 px-3 py-1 text-sm font-medium text-[#ea2261]">{Inventory.total_stock(product)} units</span>
              </article>
            </div>
          </section>

          <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <h2 class="text-2xl font-light tracking-[-0.4px]">Recent purchase orders</h2>
            <div class="mt-5 space-y-3">
              <div :if={@summary.recent_orders == []} class="rounded-xl border border-dashed border-[#e3e8ee] p-6 text-center text-[#64748d]">No purchase orders yet.</div>
              <article :for={po <- @summary.recent_orders} class="rounded-xl border border-[#e3e8ee] p-4">
                <div class="flex items-center justify-between gap-3">
                  <p class="font-medium">{po.po_number}</p>
                  <span class="rounded-full bg-[#b9b9f9]/40 px-3 py-1 text-xs font-medium text-[#15803d]">{String.replace(po.status, "_", " ")}</span>
                </div>
                <p class="mt-1 text-sm text-[#64748d]">{po.supplier && po.supplier.name}</p>
              </article>
            </div>
          </section>
        </div>

        <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
          <div class="flex flex-wrap items-end justify-between gap-4">
            <div>
              <h2 class="text-2xl font-light tracking-[-0.4px]">User roles</h2>
              <p class="mt-1 text-sm text-[#64748d]">Admins can assign access for managers and warehouse staff.</p>
            </div>
            <span class="rounded-full bg-[#f6f9fc] px-3 py-1 text-sm text-[#64748d]">{length(@users)} users</span>
          </div>
          <div class="mt-5 overflow-x-auto">
            <table class="min-w-full text-left text-sm">
              <thead class="text-xs uppercase tracking-[0.12em] text-[#64748d]"><tr><th class="py-3">User</th><th>Role</th><th>Joined</th></tr></thead>
              <tbody class="divide-y divide-[#e3e8ee]">
                <tr :for={user <- @users}>
                  <td class="py-4"><p class="font-medium text-[#0d253d]">{user.name || "Unnamed"}</p><p class="text-[#64748d]">{user.email}</p></td>
                  <td>
                    <form :if={@current_user.role == "admin"} phx-change="update_role" class="inline-flex">
                      <input type="hidden" name="user_id" value={user.id} />
                      <select name="role" class="rounded-full border border-[#e3e8ee] bg-white px-3 py-2 text-sm">
                        <option value="admin" selected={user.role == "admin"}>Admin</option>
                        <option value="manager" selected={user.role == "manager"}>Manager</option>
                        <option value="warehouse_staff" selected={user.role == "warehouse_staff"}>Warehouse Staff</option>
                        <option value="user" selected={user.role == "user"}>User</option>
                      </select>
                    </form>
                    <span :if={@current_user.role != "admin"} class="rounded-full bg-[#f6f9fc] px-3 py-1">{role_label(user.role)}</span>
                  </td>
                  <td class="text-[#64748d]">{Calendar.strftime(user.inserted_at, "%b %d, %Y")}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>
      </div>
    </.shell>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true
  attr :warning, :boolean, default: false
  defp metric(assigns) do
    ~H"""
    <div class={["rounded-2xl border bg-white p-5 shadow-sm", @warning && "border-red-100" || "border-[#e3e8ee]"]}>
      <p class="text-sm text-[#64748d]">{@label}</p>
      <p class={["mt-2 text-3xl font-light tracking-[-0.5px]", @warning && "text-[#ea2261]" || "text-[#0d253d]"]}>{@value}</p>
    </div>
    """
  end
end
