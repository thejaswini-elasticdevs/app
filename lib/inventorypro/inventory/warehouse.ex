defmodule Inventorypro.Inventory.Warehouse do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "warehouses" do
    field :name, :string
    field :location, :string

    has_many :stock_items, Inventorypro.Inventory.StockItem

    timestamps(type: :utc_datetime)
  end

  def changeset(warehouse, attrs) do
    warehouse
    |> cast(attrs, [:name, :location])
    |> validate_required([:name])
    |> validate_length(:name, max: 120)
    |> unique_constraint(:name)
  end
end
