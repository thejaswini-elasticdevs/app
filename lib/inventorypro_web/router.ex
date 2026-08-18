defmodule InventoryproWeb.Router do
  use InventoryproWeb, :router

  import InventoryproWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {InventoryproWeb.Layouts, :root}
    plug :protect_from_forgery
    # Iframe-survival CSP override. See lib/inventorypro_web/plugs/iframe_csp.ex.
    plug InventoryproWeb.Plugs.IframeCsp
    plug InventoryproWeb.Plugs.FetchCurrentUser
    # Pre-embedded auth: always assigns @current_user (nil when logged out).
    # Harmless when auth is unused; required once auth is activated.
    plug :fetch_current_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", InventoryproWeb do
    pipe_through :browser

    live "/login", LoginLive, :index

    get "/auth/google", GoogleAuthController, :start
    get "/auth/google/callback", GoogleAuthController, :callback
    get "/auth/logout", GoogleAuthController, :logout

    get "/", PageController, :home

    # Public LiveViews that READ `@current_user` (e.g. a landing page that shows
    # "Log in" vs "Dashboard") MUST live inside a live_session with the
    # :mount_current_user on_mount — the :browser plug assigns @current_user on
    # the CONN only, NOT into a LiveView socket, so without this a LiveView that
    # reads @current_user 500s at runtime with KeyError :current_user (it still
    # compiles). When you convert "/" to a LiveView, delete the PageController
    # line above and UNCOMMENT this block (add your public LiveViews inside it):
    #
    #   live_session :current_user,
    #     on_mount: [{InventoryproWeb.UserAuth, :mount_current_user}] do
    #     live "/", LandingLive
    #   end
  end

  ## Pre-embedded email + password auth (DORMANT).
  #
  # These routes work out of the box but nothing links to them and no app route
  # is gated, so the feature is invisible until activated. To ACTIVATE: add nav
  # links to /users/register & /users/log-in, and protect app routes by piping
  # them through `require_authenticated_user` (and `require_admin` for admin-only),
  # or the LiveView on_mount hooks in InventoryproWeb.UserAuth. Do NOT regenerate this —
  # restyle the templates + wire the routes.
  scope "/", InventoryproWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    get "/users/register", UserRegistrationController, :new
    post "/users/register", UserRegistrationController, :create
    get "/users/log-in", UserSessionController, :new
    post "/users/log-in", UserSessionController, :create
  end

  scope "/", InventoryproWeb do
    pipe_through :browser

    delete "/users/log-out", UserSessionController, :delete
  end

  # Pre-embedded authenticated pages (DORMANT). /users/settings works for any
  # logged-in user; it's just not linked until auth is activated. Add more
  # authenticated LiveViews inside this live_session.
  scope "/", InventoryproWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{InventoryproWeb.UserAuth, :ensure_authenticated}] do
      # Pre-embedded in-app notifications (DORMANT). Backed by Inventorypro.Notifications;
      # pair with <.notification_bell unread={…}> in your nav. Restyle on activation.
      live "/users/settings", UserSettingsLive, :edit
      live "/notifications", NotificationLive, :index
      live "/dashboard", DashboardLive, :index
      live "/products", ProductsLive, :index
      live "/stock", StockLive, :index
      live "/suppliers", SuppliersLive, :index
      live "/purchase-orders", PurchaseOrdersLive, :index
      live "/reports", ReportsLive, :index
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", InventoryproWeb do
  #   pipe_through :api
  # end
end
