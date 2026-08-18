defmodule Inventorypro.Inventory.StockItem do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "stock_items" do
    field :quantity, :integer, default: 0
    field :threshold_override, :integer

    belongs_to :product, Inventorypro.Inventory.Product
    belongs_to :warehouse, Inventorypro.Inventory.Warehouse

    timestamps(type: :utc_datetime)
  end

  def changeset(stock_item, attrs) do
    stock_item
    |> cast(attrs, [:quantity, :threshold_override, :product_id, :warehouse_id])
    |> validate_required([:quantity, :product_id, :warehouse_id])
    |> validate_number(:quantity, greater_than_or_equal_to: 0)
    |> validate_number(:threshold_override, greater_than_or_equal_to: 0)
    |> unique_constraint([:product_id, :warehouse_id])
  end
end
