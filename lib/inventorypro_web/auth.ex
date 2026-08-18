defmodule InventoryproWeb.Auth do
  @moduledoc """
  Logen tenant session helpers. Optional revalidation via GET /api/auth/tenant/me.
  """

  alias Inventorypro.LogenConfig

  @doc """
  Verifies a session_token with Logen. Returns `{:ok, user}` or `{:error, :unauthorized}`.
  Send the base64 session_token from exchange as-is in the Authorization header.
  """
  def verify_session(session_token) when is_binary(session_token) and session_token != "" do
    case Req.get(
           LogenConfig.internal_base_url() <> "/api/auth/tenant/me",
           headers: [{"authorization", "Bearer " <> session_token}]
         ) do
      {:ok, %{status: 200, body: %{"user" => user}}} -> {:ok, user}
      _ -> {:error, :unauthorized}
    end
  end

  def verify_session(_), do: {:error, :unauthorized}
end
