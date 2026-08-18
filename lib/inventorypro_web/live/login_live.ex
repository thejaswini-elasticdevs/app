defmodule InventoryproWeb.LoginLive do
  @moduledoc false
  use InventoryproWeb, :live_view

  alias Inventorypro.LogenConfig

  @impl true
  def mount(_params, _session, socket) do
    callback = InventoryproWeb.Endpoint.url() <> "/auth/google/callback"

    socket =
      socket
      |> assign(:page_title, "Sign in")
      |> assign(:oauth_error, nil)
      |> assign(:oauth_start_url, LogenConfig.tenant_oauth_start_url(callback))

    {:ok, socket, layout: false}
  rescue
    e in ArgumentError ->
      {:ok,
       socket
       |> assign(:page_title, "Sign in")
       |> assign(:oauth_start_url, nil)
       |> assign(:oauth_error, Exception.message(e)),
       layout: false}
  end
end
