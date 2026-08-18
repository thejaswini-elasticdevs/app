defmodule InventoryproWeb.UserAuth do
  @moduledoc """
  Authentication plugs + LiveView on_mount hooks for email + password auth.

  PRE-EMBEDDED (dormant). `fetch_current_user` is wired into the :browser
  pipeline so `@current_user` is always available (nil when logged out), but no
  route is gated until an app activates auth. To protect routes, an app pipes
  them through `require_authenticated_user` (controllers) or the on_mount hooks
  (LiveView). Role gating: `require_admin` / on_mount `:ensure_admin`.
  """
  use InventoryproWeb, :verified_routes

  import Plug.Conn
  import Phoenix.Controller

  alias Inventorypro.Accounts

  # Make the cookie last 60 days, matching the session-token validity.
  @max_age 60 * 60 * 24 * 60
  @remember_me_cookie "_inventorypro_web_user_remember_me"
  @remember_me_options [sign: true, max_age: @max_age, same_site: "Lax"]

  @doc "Logs the user in: rotates the session, stores a token, optional remember-me."
  def log_in_user(conn, user, params \\ %{}) do
    token = Accounts.generate_user_session_token(user)
    user_return_to = get_session(conn, :user_return_to)

    conn
    |> renew_session()
    |> put_token_in_session(token)
    |> maybe_write_remember_me_cookie(token, params)
    |> redirect(to: user_return_to || signed_in_path(conn))
  end

  defp maybe_write_remember_me_cookie(conn, token, %{"remember_me" => "true"}) do
    put_resp_cookie(conn, @remember_me_cookie, token, @remember_me_options)
  end

  defp maybe_write_remember_me_cookie(conn, _token, _params), do: conn

  defp renew_session(conn) do
    delete_csrf_token()

    conn
    |> configure_session(renew: true)
    |> clear_session()
  end

  @doc "Logs the user out, dropping the session token and remember-me cookie."
  def log_out_user(conn) do
    user_token = get_session(conn, :user_token)
    user_token && Accounts.delete_user_session_token(user_token)

    conn
    |> renew_session()
    |> delete_resp_cookie(@remember_me_cookie)
    |> redirect(to: ~p"/")
  end

  @doc "Plug: assigns `:current_user` from email/password auth or Google session auth."
  def fetch_current_user(conn, _opts) do
    {user_token, conn} = ensure_user_token(conn)
    user = user_token && Accounts.get_user_by_session_token(user_token)
    assign(conn, :current_user, user || conn.assigns[:current_user])
  end

  defp ensure_user_token(conn) do
    if token = get_session(conn, :user_token) do
      {token, conn}
    else
      conn = fetch_cookies(conn, signed: [@remember_me_cookie])

      if token = conn.cookies[@remember_me_cookie] do
        {token, put_token_in_session(conn, token)}
      else
        {nil, conn}
      end
    end
  end

  @doc """
  on_mount hooks for LiveView:
    * `:mount_current_user` — assign current_user (no redirect)
    * `:ensure_authenticated` — redirect to login if not signed in
    * `:ensure_admin` — redirect home unless the user is an admin
    * `:redirect_if_user_is_authenticated` — bounce signed-in users away from login/register
  """
  def on_mount(:mount_current_user, _params, session, socket) do
    {:cont, mount_current_user(socket, session)}
  end

  def on_mount(:ensure_authenticated, _params, session, socket) do
    socket = mount_current_user(socket, session)

    if socket.assigns.current_user do
      {:cont, socket}
    else
      socket =
        socket
        |> Phoenix.LiveView.put_flash(:error, "You must log in to access this page.")
        |> Phoenix.LiveView.redirect(to: ~p"/login")

      {:halt, socket}
    end
  end

  def on_mount(:ensure_admin, _params, session, socket) do
    socket = mount_current_user(socket, session)
    user = socket.assigns.current_user

    if user && user.role == "admin" do
      {:cont, socket}
    else
      socket =
        socket
        |> Phoenix.LiveView.put_flash(:error, "You do not have access to that page.")
        |> Phoenix.LiveView.redirect(to: ~p"/")

      {:halt, socket}
    end
  end

  def on_mount(:redirect_if_user_is_authenticated, _params, session, socket) do
    socket = mount_current_user(socket, session)

    if socket.assigns.current_user do
      {:halt, Phoenix.LiveView.redirect(socket, to: signed_in_path(socket))}
    else
      {:cont, socket}
    end
  end

  defp mount_current_user(socket, session) do
    Phoenix.Component.assign_new(socket, :current_user, fn ->
      if token = session["user_token"] do
        Accounts.get_user_by_session_token(token)
      else
        normalize_session_user(session["current_user"])
      end
    end)
  end

  defp normalize_session_user(%{"email" => email} = user) do
    %{
      id: nil,
      email: email,
      name: Map.get(user, "name"),
      role: "user",
      auth_provider: "google",
      picture: Map.get(user, "picture"),
      google_id: Map.get(user, "google_id")
    }
  end

  defp normalize_session_user(%{email: _email} = user) do
    Map.merge(%{id: nil, role: "user", auth_provider: "google"}, user)
  end

  defp normalize_session_user(_), do: nil

  @doc "Plug: bounce signed-in users away from login/register pages."
  def redirect_if_user_is_authenticated(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
      |> redirect(to: signed_in_path(conn))
      |> halt()
    else
      conn
    end
  end

  @doc "Plug: require a signed-in user; otherwise store the path and redirect to login."
  def require_authenticated_user(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
    else
      conn
      |> put_flash(:error, "You must log in to access this page.")
      |> maybe_store_return_to()
      |> redirect(to: ~p"/login")
      |> halt()
    end
  end

  @doc "Plug: require an admin user (use after require_authenticated_user)."
  def require_admin(conn, _opts) do
    user = conn.assigns[:current_user]

    if user && user.role == "admin" do
      conn
    else
      conn
      |> put_flash(:error, "You do not have access to that page.")
      |> redirect(to: ~p"/")
      |> halt()
    end
  end

  defp put_token_in_session(conn, token) do
    put_session(conn, :user_token, token)
  end

  defp maybe_store_return_to(%{method: "GET"} = conn) do
    put_session(conn, :user_return_to, current_path(conn))
  end

  defp maybe_store_return_to(conn), do: conn

  @doc "Where to send a user after login. Apps can override (e.g. /dashboard)."
  def signed_in_path(_conn), do: ~p"/dashboard"
end
