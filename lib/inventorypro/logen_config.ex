defmodule Inventorypro.LogenConfig do
  @moduledoc false

  @otp_app :inventorypro

  @doc "Logen platform URL for browser redirects (NOT the tenant preview host)."
  def base_url do
    case Application.get_env(@otp_app, :logen_base_url) do
      url when is_binary(url) and url != "" ->
        String.trim_trailing(url, "/")

      _ ->
        case os_env("LOGEN_BASE_URL") do
          nil -> raise_config_error(missing_base_url_message())
          url -> String.trim_trailing(url, "/")
        end
    end
  end

  @doc "Logen platform URL for server-to-server API calls from inside the container."
  def internal_base_url do
    case Application.get_env(@otp_app, :logen_internal_base_url) do
      url when is_binary(url) and url != "" ->
        String.trim_trailing(url, "/")

      _ ->
        case os_env("LOGEN_INTERNAL_BASE_URL") do
          nil -> base_url()
          url -> String.trim_trailing(url, "/")
        end
    end
  end

  @doc "This tenant app's UUID (tenant_id for Logen OAuth)."
  def app_uuid do
    case Application.get_env(@otp_app, :logen_app_uuid) do
      uuid when is_binary(uuid) and uuid != "" ->
        uuid

      _ ->
        os_env("LOGEN_APP_UUID") ||
          raise_config_error("LOGEN_APP_UUID is missing — redeploy the app container.")
    end
  end

  @doc """
  Absolute URL to start Logen-proxied Google OAuth.

  MUST be used for browser redirects. Never build this from `Endpoint.url/0` —
  that is the tenant preview host, not Logen.
  """
  def tenant_oauth_start_url(tenant_callback_url) when is_binary(tenant_callback_url) do
    url = base_url()

    unless absolute_http_url?(url) do
      raise_config_error(
        "LOGEN_BASE_URL must be an absolute http(s) URL (got #{inspect(url)}). " <>
          "Redeploy the app container so Logen injects LOGEN_BASE_URL."
      )
    end

    url <>
      "/auth/tenant/google?tenant_id=" <>
      app_uuid() <>
      "&redirect_uri=" <>
      URI.encode_www_form(tenant_callback_url)
  end

  # Reads an OS env var, normalizing "" and unset to nil. Logen injects the
  # LOGEN_* identity vars at container-create time; this is the fallback path for
  # when app config never received them (legacy runtime.exs / rename skew).
  defp os_env(var) do
    case System.get_env(var) do
      value when is_binary(value) and value != "" -> value
      _ -> nil
    end
  end

  # There is NO default Logen host. A hardcoded one (this used to fall back to
  # "https://logen.io") silently sends every sign-in to production regardless of which
  # Logen actually owns this app — a desktop-run app, a staging deploy, and a local dev
  # app all looked correct and all landed on prod, where their tenant_id means nothing.
  # Failing loudly names the one thing that is actually wrong.
  defp missing_base_url_message do
    "LOGEN_BASE_URL is not set — this app does not know which Logen to send sign-in " <>
      "to. Logen injects it when the app is started or deployed; redeploy the app (or " <>
      "restart it from the Logen desktop app) to get it."
  end

  defp absolute_http_url?(url) do
    case URI.parse(url) do
      %URI{scheme: scheme, host: host} when scheme in ["http", "https"] and is_binary(host) and host != "" ->
        true

      _ ->
        false
    end
  end

  defp raise_config_error(message), do: raise(ArgumentError, message)
end
