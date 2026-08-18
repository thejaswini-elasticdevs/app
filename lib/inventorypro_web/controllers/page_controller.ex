defmodule InventoryproWeb.PageController do
  use InventoryproWeb, :controller

  def home(conn, _params) do
    conn
    |> assign(:page_title, "InventoryPro — Inventory management in one clear view")
    |> assign(:page_description, "Manage products, suppliers, stock levels, purchase orders, low-stock alerts, reports, and roles from one professional inventory operations dashboard.")
    |> render(:home)
  end
end
