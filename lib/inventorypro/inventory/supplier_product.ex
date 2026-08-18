defmodule Inventorypro.Inventory.SupplierProduct do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "supplier_products" do
    field :supplier_sku, :string
    field :price, :decimal

    belongs_to :supplier, Inventorypro.Inventory.Supplier
    belongs_to :product, Inventorypro.Inventory.Product

    timestamps(type: :utc_datetime)
  end

  def changeset(supplier_product, attrs) do
    supplier_product
    |> cast(attrs, [:supplier_sku, :price, :supplier_id, :product_id])
    |> validate_required([:supplier_id, :product_id])
    |> unique_constraint([:supplier_id, :product_id])
  end
end
