defmodule Inventorypro.Inventory.Supplier do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "suppliers" do
    field :name, :string
    field :email, :string
    field :phone, :string
    field :lead_time_days, :integer

    has_many :purchase_orders, Inventorypro.Inventory.PurchaseOrder
    has_many :supplier_products, Inventorypro.Inventory.SupplierProduct

    timestamps(type: :utc_datetime)
  end

  def changeset(supplier, attrs) do
    supplier
    |> cast(attrs, [:name, :email, :phone, :lead_time_days])
    |> validate_required([:name])
    |> validate_length(:name, max: 180)
    |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/, message: "must be valid", allow_nil: true)
    |> validate_number(:lead_time_days, greater_than_or_equal_to: 0)
    |> unique_constraint(:name)
  end
end
