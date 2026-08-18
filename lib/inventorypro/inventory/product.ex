defmodule Inventorypro.Inventory.Product do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "products" do
    field :name, :string
    field :sku, :string
    field :category, :string
    field :unit_cost, :decimal, default: 0
    field :reorder_threshold, :integer, default: 0
    field :active, :boolean, default: true

    has_many :stock_items, Inventorypro.Inventory.StockItem
    has_many :supplier_products, Inventorypro.Inventory.SupplierProduct
    has_many :purchase_order_items, Inventorypro.Inventory.PurchaseOrderItem

    timestamps(type: :utc_datetime)
  end

  def changeset(product, attrs) do
    product
    |> cast(attrs, [:name, :sku, :category, :unit_cost, :reorder_threshold, :active])
    |> validate_required([:name, :sku, :reorder_threshold])
    |> validate_number(:reorder_threshold, greater_than_or_equal_to: 0)
    |> validate_length(:name, max: 180)
    |> validate_length(:sku, max: 80)
    |> unique_constraint(:sku)
  end
end
