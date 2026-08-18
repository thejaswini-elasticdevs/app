defmodule Inventorypro.Inventory.PurchaseOrder do
  use Ecto.Schema
  import Ecto.Changeset

  @statuses ["draft", "ordered", "partially_received", "received", "cancelled"]

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "purchase_orders" do
    field :po_number, :string
    field :status, :string, default: "draft"
    field :expected_on, :date
    field :received_on, :date
    field :notes, :string

    belongs_to :supplier, Inventorypro.Inventory.Supplier
    belongs_to :created_by, Inventorypro.Accounts.User
    has_many :items, Inventorypro.Inventory.PurchaseOrderItem

    timestamps(type: :utc_datetime)
  end

  def changeset(po, attrs) do
    po
    |> cast(attrs, [:po_number, :status, :expected_on, :received_on, :notes, :supplier_id, :created_by_id])
    |> validate_required([:po_number, :status, :supplier_id])
    |> validate_inclusion(:status, @statuses)
    |> unique_constraint(:po_number)
  end
end
