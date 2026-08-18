defmodule InventoryproWeb.GoogleAuthController do
  @moduledoc false
  use InventoryproWeb, :controller

  alias Inventorypro.LogenConfig

  # Browser redirect to Logen OAuth proxy on the Logen host (NOT the preview host).
  def start(conn, _params) do
    callback = InventoryproWeb.Endpoint.url() <> "/auth/google/callback"

    redirect(conn, external: LogenConfig.tenant_oauth_start_url(callback))
  rescue
    e in ArgumentError ->
      conn
      |> put_flash(:error, Exception.message(e))
      |> redirect(to: ~p"/login")
  end

  # Logen redirects here with ?session_id= after Google auth.
  # Exchange server-to-server via LogenConfig.internal_base_url/0.
  def callback(conn, %{"session_id" => session_id}) do
    case Req.post(
           LogenConfig.internal_base_url() <> "/api/auth/tenant/exchange",
           json: %{session_id: session_id, tenant_id: LogenConfig.app_uuid()}
         ) do
      {:ok, %{status: 200, body: %{"session_token" => token, "user" => user}}} ->
        conn
        |> put_session(:session_token, token)
        |> put_session(:current_user, user)
        |> redirect(to: ~p"/dashboard")

      _ ->
        conn
        |> put_flash(:error, "Sign-in failed. Please try again.")
        |> redirect(to: ~p"/login")
    end
  rescue
    e in ArgumentError ->
      conn
      |> put_flash(:error, Exception.message(e))
      |> redirect(to: ~p"/login")
  end

  def callback(conn, %{"error" => _}) do
    conn
    |> put_flash(:error, "Google sign-in was cancelled.")
    |> redirect(to: ~p"/login")
  end

  def logout(conn, _params) do
    conn
    |> clear_session()
    |> put_flash(:info, "You've been signed out.")
    |> redirect(to: ~p"/login")
  end
end
