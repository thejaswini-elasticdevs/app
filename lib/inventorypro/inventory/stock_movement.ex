defmodule Inventorypro.Inventory.StockMovement do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "stock_movements" do
    field :movement_type, :string
    field :quantity, :integer
    field :occurred_at, :utc_datetime
    field :note, :string

    belongs_to :product, Inventorypro.Inventory.Product
    belongs_to :warehouse, Inventorypro.Inventory.Warehouse
    belongs_to :purchase_order, Inventorypro.Inventory.PurchaseOrder

    timestamps(type: :utc_datetime)
  end

  def changeset(movement, attrs) do
    movement
    |> cast(attrs, [:movement_type, :quantity, :occurred_at, :note, :product_id, :warehouse_id, :purchase_order_id])
    |> validate_required([:movement_type, :quantity, :occurred_at, :product_id, :warehouse_id])
    |> validate_number(:quantity, not_equal_to: 0)
  end
end
