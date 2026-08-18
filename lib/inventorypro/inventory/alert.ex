defmodule Inventorypro.Inventory.Alert do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "alerts" do
    field :alert_type, :string
    field :status, :string, default: "open"
    field :message, :string
    field :triggered_at, :utc_datetime

    belongs_to :product, Inventorypro.Inventory.Product
    belongs_to :warehouse, Inventorypro.Inventory.Warehouse

    timestamps(type: :utc_datetime)
  end

  def changeset(alert, attrs) do
    alert
    |> cast(attrs, [:alert_type, :status, :message, :triggered_at, :product_id, :warehouse_id])
    |> validate_required([:alert_type, :status, :message, :triggered_at, :product_id])
    |> validate_inclusion(:status, ["open", "resolved"])
  end
end
