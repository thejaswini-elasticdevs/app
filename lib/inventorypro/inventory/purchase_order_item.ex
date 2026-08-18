defmodule Inventorypro.Inventory.PurchaseOrderItem do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "purchase_order_items" do
    field :quantity_ordered, :integer
    field :quantity_received, :integer, default: 0
    field :unit_cost, :decimal, default: 0

    belongs_to :purchase_order, Inventorypro.Inventory.PurchaseOrder
    belongs_to :product, Inventorypro.Inventory.Product

    timestamps(type: :utc_datetime)
  end

  def changeset(item, attrs) do
    item
    |> cast(attrs, [:quantity_ordered, :quantity_received, :unit_cost, :purchase_order_id, :product_id])
    |> validate_required([:quantity_ordered, :unit_cost, :purchase_order_id, :product_id])
    |> validate_number(:quantity_ordered, greater_than: 0)
    |> validate_number(:quantity_received, greater_than_or_equal_to: 0)
  end
end
