import Config

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts, so it is typically used to load production configuration
# and secrets from environment variables or elsewhere. Do not define
# any compile-time configuration in here, as it won't be applied.
# The block below contains prod specific runtime configuration.

# ## Using releases
#
# If you use `mix release`, you need to explicitly enable the server
# by passing the PHX_SERVER=true when you start it:
#
#     PHX_SERVER=true bin/inventorypro start
#
# Alternatively, you can use `mix phx.gen.release` to generate a `bin/server`
# script that automatically sets the env var above.
if System.get_env("PHX_SERVER") do
  config :inventorypro, InventoryproWeb.Endpoint, server: true
end

config :inventorypro, InventoryproWeb.Endpoint, http: [port: String.to_integer(System.get_env("PORT", "4000"))]

# Logen platform identity — injected by Logen when the app is deployed.
# logen_app_uuid: this app's UUID, used to identify the tenant in auth requests.
# logen_base_url: public Logen URL (browser → Logen); MUST differ from PHX_HOST / preview URL.
# logen_internal_base_url: Logen URL reachable from inside the container (container → Logen);
#   in local dev this is http://host.docker.internal:<port> to reach the host machine.
config :inventorypro, logen_app_uuid: System.get_env("LOGEN_APP_UUID") || ""

# Compute the URLs in bindings first. A multi-line `case` used DIRECTLY as a
# `config` value (`config :inventorypro, key: case ... do`) is parsed as `case(...)` —
# a function call — and fails to compile ("undefined function case/1"). Bind to
# a variable, then pass the variable to `config`.
#
# There is deliberately NO default host. This used to fall back to "https://logen.io",
# which quietly pointed every app whose env was missing the var — a desktop-run app, a
# staging deploy — at production, where its tenant_id means nothing. `LogenConfig` raises
# a named error instead, so `nil` here is what lets that error be reached.
logen_base_url =
  case System.get_env("LOGEN_BASE_URL") do
    url when is_binary(url) and url != "" -> url
    _ -> nil
  end

logen_internal_base_url =
  case System.get_env("LOGEN_INTERNAL_BASE_URL") do
    url when is_binary(url) and url != "" -> url
    _ -> logen_base_url
  end

config :inventorypro, logen_base_url: logen_base_url
config :inventorypro, logen_internal_base_url: logen_internal_base_url

if config_env() == :prod do
  database_url =
    System.get_env("DATABASE_URL") ||
      raise """
      environment variable DATABASE_URL is missing.
      For example: ecto://USER:PASS@HOST/DATABASE
      """

  maybe_ipv6 = if System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: []

  config :inventorypro, Inventorypro.Repo,
    # ssl: true,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
    # For machines with several cores, consider starting multiple pools of `pool_size`
    # pool_count: 4,
    socket_options: maybe_ipv6

  # The secret key base is used to sign/encrypt cookies and other secrets.
  # A default value is used in config/dev.exs and config/test.exs but you
  # want to use a different value for prod and you most likely don't want
  # to check this value into version control, so we use an environment
  # variable instead.
  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  host = System.get_env("PHX_HOST") || "example.com"

  config :inventorypro, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

  config :inventorypro, InventoryproWeb.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    # Logen injects LOGEN_ALLOWED_ORIGINS (the app's PHX_HOST + any custom domain)
    # so LiveView accepts WebSocket/longpoll origins from every proxied host.
    # Unset => default to the :url host (correct when there is no custom domain).
    check_origin:
      (case System.get_env("LOGEN_ALLOWED_ORIGINS") do
         origins when is_binary(origins) and origins != "" ->
           String.split(origins, ",", trim: true)

         _ ->
           true
       end),
    http: [
      # Enable IPv6 and bind on all interfaces.
      # Set it to  {0, 0, 0, 0, 0, 0, 0, 1} for local network only access.
      # See the documentation on https://hexdocs.pm/bandit/Bandit.html#t:options/0
      # for details about using IPv6 vs IPv4 and loopback vs public addresses.
      ip: {0, 0, 0, 0, 0, 0, 0, 0}
    ],
    secret_key_base: secret_key_base

  # ## SSL Support
  #
  # To get SSL working, you will need to add the `https` key
  # to your endpoint configuration:
  #
  #     config :inventorypro, InventoryproWeb.Endpoint,
  #       https: [
  #         ...,
  #         port: 443,
  #         cipher_suite: :strong,
  #         keyfile: System.get_env("SOME_APP_SSL_KEY_PATH"),
  #         certfile: System.get_env("SOME_APP_SSL_CERT_PATH")
  #       ]
  #
  # The `cipher_suite` is set to `:strong` to support only the
  # latest and more secure SSL ciphers. This means old browsers
  # and clients may not be supported. You can set it to
  # `:compatible` for wider support.
  #
  # `:keyfile` and `:certfile` expect an absolute path to the key
  # and cert in disk or a relative path inside priv, for example
  # "priv/ssl/server.key". For all supported SSL configuration
  # options, see https://hexdocs.pm/plug/Plug.SSL.html#configure/1
  #
  # We also recommend setting `force_ssl` in your config/prod.exs,
  # ensuring no data is ever sent via http, always redirecting to https:
  #
  #     config :inventorypro, InventoryproWeb.Endpoint,
  #       force_ssl: [hsts: true]
  #
  # Check `Plug.SSL` for all available options in `force_ssl`.
end
