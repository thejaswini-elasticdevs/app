defmodule Inventorypro.Inventory do
  @moduledoc "Inventory, supplier, stock, purchase-order, alert, and reporting workflows."

  import Ecto.Query, warn: false
  alias Ecto.Multi
  alias Inventorypro.Repo
  alias Inventorypro.Inventory.{Alert, Product, PurchaseOrder, PurchaseOrderItem, StockItem, StockMovement, Supplier, Warehouse}

  def list_products(filters \\ %{}) do
    Product
    |> order_by([p], asc: p.name)
    |> preload([:stock_items, :supplier_products])
    |> Repo.all()
    |> Repo.preload(stock_items: [:warehouse], supplier_products: [:supplier])
    |> filter_products(filters)
  end

  def list_categories do
    Repo.all(from p in Product, where: not is_nil(p.category), distinct: true, select: p.category, order_by: p.category)
  end

  def create_product(attrs) do
    quantity = parse_int(Map.get(attrs, "quantity"), 0)

    Multi.new()
    |> Multi.run(:warehouse, fn _repo, _ -> {:ok, default_warehouse()} end)
    |> Multi.insert(:product, Product.changeset(%Product{}, attrs))
    |> Multi.insert(:stock, fn %{product: product, warehouse: warehouse} ->
      StockItem.changeset(%StockItem{}, %{product_id: product.id, warehouse_id: warehouse.id, quantity: quantity})
    end)
    |> Multi.run(:alerts, fn _repo, %{product: product, stock: stock, warehouse: warehouse} ->
      maybe_upsert_low_stock_alert(product, stock, warehouse)
      {:ok, :checked}
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{product: product}} -> {:ok, product}
      {:error, _step, changeset, _changes} -> {:error, changeset}
    end
  end

  def list_suppliers do
    Repo.all(from s in Supplier, order_by: [asc: s.name], preload: [:purchase_orders])
  end

  def create_supplier(attrs), do: %Supplier{} |> Supplier.changeset(attrs) |> Repo.insert()

  def list_warehouses, do: Repo.all(from w in Warehouse, order_by: [asc: w.name])

  def list_stock_items(filters \\ %{}) do
    StockItem
    |> order_by([s], desc: s.updated_at)
    |> preload([:warehouse, :product])
    |> Repo.all()
    |> Enum.filter(fn item ->
      search = String.downcase(to_string(filters["q"] || ""))
      search == "" || String.contains?(String.downcase(item.product.name <> " " <> item.product.sku <> " " <> item.warehouse.name), search)
    end)
  end

  def adjust_stock(stock_item_id, quantity) do
    stock_item = Repo.get!(StockItem, stock_item_id) |> Repo.preload([:product, :warehouse])
    qty = max(parse_int(quantity, stock_item.quantity), 0)

    Multi.new()
    |> Multi.update(:stock_item, StockItem.changeset(stock_item, %{quantity: qty}))
    |> Multi.insert(:movement, StockMovement.changeset(%StockMovement{}, %{
      product_id: stock_item.product_id,
      warehouse_id: stock_item.warehouse_id,
      quantity: qty - stock_item.quantity,
      movement_type: "adjustment",
      occurred_at: DateTime.utc_now() |> DateTime.truncate(:second),
      note: "Manual stock count update"
    }))
    |> Multi.run(:alert, fn _repo, %{stock_item: updated} ->
      maybe_upsert_low_stock_alert(stock_item.product, updated, stock_item.warehouse)
      {:ok, :checked}
    end)
    |> Repo.transaction()
  end

  def low_stock_products do
    list_products(%{"status" => "low"})
  end

  def list_alerts do
    Alert
    |> order_by([a], desc: a.triggered_at)
    |> preload([:product, :warehouse])
    |> Repo.all()
  end

  def list_purchase_orders do
    PurchaseOrder
    |> order_by([po], desc: po.inserted_at)
    |> preload([:supplier, items: [:product]])
    |> Repo.all()
  end

  def create_purchase_order(attrs, user) do
    item_attrs = %{
      product_id: attrs["product_id"],
      quantity_ordered: parse_int(attrs["quantity_ordered"], 1),
      unit_cost: parse_decimal(attrs["unit_cost"])
    }

    Multi.new()
    |> Multi.insert(:po, PurchaseOrder.changeset(%PurchaseOrder{}, %{
      po_number: next_po_number(),
      status: "draft",
      expected_on: parse_date(attrs["expected_on"]),
      notes: attrs["notes"],
      supplier_id: attrs["supplier_id"],
      created_by_id: user && user.id
    }))
    |> Multi.insert(:item, fn %{po: po} ->
      PurchaseOrderItem.changeset(%PurchaseOrderItem{}, Map.put(item_attrs, :purchase_order_id, po.id))
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{po: po}} -> {:ok, Repo.preload(po, [:supplier, items: [:product]])}
      {:error, _step, changeset, _changes} -> {:error, changeset}
    end
  end

  def update_purchase_order_status(id, status) when status in ["draft", "ordered", "cancelled"] do
    po = Repo.get!(PurchaseOrder, id)
    po |> PurchaseOrder.changeset(%{status: status}) |> Repo.update()
  end

  def receive_purchase_order(id) do
    po = Repo.get!(PurchaseOrder, id) |> Repo.preload([:supplier, items: [:product]])

    if po.status == "cancelled" do
      {:error, :cancelled}
    else
      warehouse = default_warehouse()

      Multi.new()
      |> Multi.update(:po, PurchaseOrder.changeset(po, %{status: "received", received_on: Date.utc_today()}))
      |> receive_items(po.items, warehouse)
      |> Repo.transaction()
    end
  end

  def dashboard_summary do
    products = list_products(%{})
    orders = list_purchase_orders()
    alerts = list_alerts()

    %{
      product_count: length(products),
      total_units: Enum.reduce(products, 0, &(total_stock(&1) + &2)),
      low_stock_count: length(Enum.filter(products, &low_stock?/1)),
      supplier_count: Repo.aggregate(Supplier, :count),
      active_order_count: Enum.count(orders, &(&1.status in ["draft", "ordered", "partially_received"])),
      inventory_value: inventory_value(products),
      low_products: Enum.take(Enum.filter(products, &low_stock?/1), 6),
      recent_orders: Enum.take(orders, 5),
      open_alerts: Enum.take(Enum.filter(alerts, &(&1.status == "open")), 5)
    }
  end

  def reports do
    products = list_products(%{})
    orders = list_purchase_orders()

    %{
      inventory_value: inventory_value(products),
      units: Enum.reduce(products, 0, &(total_stock(&1) + &2)),
      low_stock_count: Enum.count(products, &low_stock?/1),
      categories: products |> Enum.group_by(&(&1.category || "Uncategorized")) |> Enum.map(fn {cat, items} -> {cat, length(items), Enum.reduce(items, 0, &(total_stock(&1) + &2))} end),
      supplier_count: Repo.aggregate(Supplier, :count),
      order_count: length(orders),
      received_count: Enum.count(orders, &(&1.status == "received"))
    }
  end

  def total_stock(%Product{stock_items: items}) when is_list(items), do: Enum.reduce(items, 0, &((&1.quantity || 0) + &2))
  def total_stock(_), do: 0

  def low_stock?(%Product{} = product), do: total_stock(product) <= (product.reorder_threshold || 0)

  def money(nil), do: "$0.00"
  def money(decimal), do: "$" <> Decimal.to_string(decimal, :normal)

  defp filter_products(products, filters) do
    q = String.downcase(to_string(filters["q"] || ""))
    category = to_string(filters["category"] || "")
    status = to_string(filters["status"] || "")

    Enum.filter(products, fn p ->
      matches_q = q == "" || String.contains?(String.downcase(p.name <> " " <> p.sku <> " " <> to_string(p.category)), q)
      matches_category = category == "" || p.category == category
      matches_status = status == "" || (status == "low" && low_stock?(p)) || (status == "healthy" && !low_stock?(p))
      matches_q && matches_category && matches_status
    end)
  end

  defp default_warehouse do
    Repo.get_by(Warehouse, name: "Main Warehouse") || Repo.insert!(Warehouse.changeset(%Warehouse{}, %{name: "Main Warehouse", location: "Primary receiving"}))
  end

  defp maybe_upsert_low_stock_alert(product, stock, warehouse) do
    if stock.quantity <= (stock.threshold_override || product.reorder_threshold || 0) do
      attrs = %{
        product_id: product.id,
        warehouse_id: warehouse.id,
        alert_type: "low_stock",
        status: "open",
        message: "#{product.name} is at #{stock.quantity} units in #{warehouse.name}, below the reorder threshold.",
        triggered_at: DateTime.utc_now() |> DateTime.truncate(:second)
      }

      %Alert{} |> Alert.changeset(attrs) |> Repo.insert()
    else
      {:ok, :none}
    end
  end

  defp receive_items(multi, items, warehouse) do
    Enum.reduce(items, multi, fn item, acc ->
      acc
      |> Multi.run({:stock, item.id}, fn repo, _ ->
        stock = repo.get_by(StockItem, product_id: item.product_id, warehouse_id: warehouse.id) || %StockItem{product_id: item.product_id, warehouse_id: warehouse.id, quantity: 0}
        StockItem.changeset(stock, %{quantity: (stock.quantity || 0) + item.quantity_ordered}) |> repo.insert_or_update()
      end)
      |> Multi.update({:item, item.id}, PurchaseOrderItem.changeset(item, %{quantity_received: item.quantity_ordered}))
      |> Multi.insert({:movement, item.id}, StockMovement.changeset(%StockMovement{}, %{
        product_id: item.product_id,
        warehouse_id: warehouse.id,
        purchase_order_id: item.purchase_order_id,
        movement_type: "purchase_order_receipt",
        quantity: item.quantity_ordered,
        occurred_at: DateTime.utc_now() |> DateTime.truncate(:second),
        note: "Received from purchase order"
      }))
    end)
  end

  defp inventory_value(products) do
    Enum.reduce(products, Decimal.new("0"), fn product, acc ->
      Decimal.add(acc, Decimal.mult(product.unit_cost || Decimal.new("0"), Decimal.new(total_stock(product))))
    end)
  end

  defp next_po_number, do: "PO-" <> (:erlang.unique_integer([:positive]) |> Integer.to_string() |> String.pad_leading(5, "0"))

  defp parse_int(value, default) do
    case Integer.parse(to_string(value || "")) do
      {int, _} -> int
      :error -> default
    end
  end

  defp parse_decimal(nil), do: Decimal.new("0")
  defp parse_decimal(""), do: Decimal.new("0")
  defp parse_decimal(value), do: Decimal.new(to_string(value))

  defp parse_date(nil), do: nil
  defp parse_date(""), do: nil
  defp parse_date(value), do: Date.from_iso8601!(value)
end
