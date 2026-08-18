defmodule InventoryproWeb.PageController do
  use InventoryproWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
