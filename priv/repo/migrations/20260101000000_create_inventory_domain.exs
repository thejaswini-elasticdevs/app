defmodule Inventorypro.Repo.Migrations.CreateInventoryDomain do
  use Ecto.Migration

  def change do
    create table(:warehouses, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :location, :string
      timestamps(type: :utc_datetime)
    end

    create unique_index(:warehouses, [:name])

    create table(:suppliers, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :email, :string
      add :phone, :string
      add :lead_time_days, :integer
      timestamps(type: :utc_datetime)
    end

    create unique_index(:suppliers, [:name])

    create table(:products, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :sku, :string, null: false
      add :category, :string
      add :unit_cost, :decimal, precision: 12, scale: 2, default: 0
      add :reorder_threshold, :integer, null: false, default: 0
      add :active, :boolean, null: false, default: true
      timestamps(type: :utc_datetime)
    end

    create unique_index(:products, [:sku])
    create index(:products, [:category])

    create table(:stock_items, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :quantity, :integer, null: false, default: 0
      add :threshold_override, :integer
      add :product_id, references(:products, type: :binary_id, on_delete: :delete_all), null: false
      add :warehouse_id, references(:warehouses, type: :binary_id, on_delete: :delete_all), null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:stock_items, [:product_id, :warehouse_id])
    create index(:stock_items, [:warehouse_id])

    create table(:supplier_products, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :supplier_sku, :string
      add :price, :decimal, precision: 12, scale: 2
      add :supplier_id, references(:suppliers, type: :binary_id, on_delete: :delete_all), null: false
      add :product_id, references(:products, type: :binary_id, on_delete: :delete_all), null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:supplier_products, [:supplier_id, :product_id])

    create table(:purchase_orders, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :po_number, :string, null: false
      add :status, :string, null: false, default: "draft"
      add :expected_on, :date
      add :received_on, :date
      add :notes, :text
      add :supplier_id, references(:suppliers, type: :binary_id, on_delete: :nilify_all), null: false
      add :created_by_id, references(:users, type: :binary_id, on_delete: :nilify_all)
      timestamps(type: :utc_datetime)
    end

    create unique_index(:purchase_orders, [:po_number])
    create index(:purchase_orders, [:status])
    create index(:purchase_orders, [:supplier_id])

    create table(:purchase_order_items, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :quantity_ordered, :integer, null: false
      add :quantity_received, :integer, null: false, default: 0
      add :unit_cost, :decimal, precision: 12, scale: 2, null: false, default: 0
      add :purchase_order_id, references(:purchase_orders, type: :binary_id, on_delete: :delete_all), null: false
      add :product_id, references(:products, type: :binary_id, on_delete: :nilify_all), null: false
      timestamps(type: :utc_datetime)
    end

    create index(:purchase_order_items, [:purchase_order_id])
    create index(:purchase_order_items, [:product_id])

    create table(:stock_movements, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :movement_type, :string, null: false
      add :quantity, :integer, null: false
      add :occurred_at, :utc_datetime, null: false
      add :note, :text
      add :product_id, references(:products, type: :binary_id, on_delete: :nilify_all), null: false
      add :warehouse_id, references(:warehouses, type: :binary_id, on_delete: :nilify_all), null: false
      add :purchase_order_id, references(:purchase_orders, type: :binary_id, on_delete: :nilify_all)
      timestamps(type: :utc_datetime)
    end

    create index(:stock_movements, [:product_id])
    create index(:stock_movements, [:warehouse_id])

    create table(:alerts, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :alert_type, :string, null: false
      add :status, :string, null: false, default: "open"
      add :message, :text, null: false
      add :triggered_at, :utc_datetime, null: false
      add :product_id, references(:products, type: :binary_id, on_delete: :delete_all), null: false
      add :warehouse_id, references(:warehouses, type: :binary_id, on_delete: :nilify_all)
      timestamps(type: :utc_datetime)
    end

    create index(:alerts, [:status])
    create index(:alerts, [:product_id])
  end
end
