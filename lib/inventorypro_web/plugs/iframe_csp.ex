defmodule InventoryproWeb.Plugs.IframeCsp do
  @moduledoc """
  Sets the Content-Security-Policy header required for the Logen preview
  iframe to embed this app.

  ## Why this exists

  Phoenix 1.8's default `:put_secure_browser_headers` sets
  `frame-ancestors 'self'`, which blocks the Logen preview UI from
  embedding the app in its iframe. The result is a blank iframe with a
  CSP violation logged in the browser console.

  This plug overrides only the `content-security-policy` response header
  with `frame-ancestors *;` so the preview can render. All other
  default secure-browser headers (X-Content-Type-Options, etc.) are
  preserved by the underlying Phoenix call.

  ## DO NOT REMOVE

  Removing this plug — or the `plug InventoryproWeb.Plugs.IframeCsp` line in
  `router.ex` — breaks the in-product preview for every user of this
  app. There is no other place in this app that overrides Phoenix's
  default CSP.

  If you need to TIGHTEN the CSP further (e.g. add `script-src`),
  modify this file rather than removing it.
  """

  @behaviour Plug

  import Phoenix.Controller, only: [put_secure_browser_headers: 2]

  # base-uri 'self'  → prevents <base> tag injection attacks
  # frame-ancestors * → allows the Logen preview UI to embed us in an iframe
  @csp %{"content-security-policy" => "base-uri 'self'; frame-ancestors *;"}

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts), do: put_secure_browser_headers(conn, @csp)
end
