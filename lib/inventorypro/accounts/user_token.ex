defmodule Inventorypro.Accounts.UserToken do
  @moduledoc """
  Session tokens for authenticated users. PRE-EMBEDDED (dormant) — part of the
  email+password auth feature. A random token is stored hashed in the DB and put
  in the session cookie; logging out deletes it (revocable sessions).
  """
  use Ecto.Schema
  import Ecto.Query
  alias Inventorypro.Accounts.UserToken

  @rand_size 32
  # Session tokens are valid for 60 days unless logged out sooner.
  @session_validity_in_days 60

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "users_tokens" do
    field :token, :binary
    field :context, :string
    belongs_to :user, Inventorypro.Accounts.User

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc "Builds a session token and its DB record for the given user."
  def build_session_token(user) do
    token = :crypto.strong_rand_bytes(@rand_size)
    {token, %UserToken{token: token, context: "session", user_id: user.id}}
  end

  @doc "Query that returns the user for a valid, non-expired session token."
  def verify_session_token_query(token) do
    query =
      from token in by_token_and_context_query(token, "session"),
        join: user in assoc(token, :user),
        where: token.inserted_at > ago(@session_validity_in_days, "day"),
        select: user

    {:ok, query}
  end

  @doc "Query for a token + context pair."
  def by_token_and_context_query(token, context) do
    from UserToken, where: [token: ^token, context: ^context]
  end

  @doc "Query for all tokens of a user across the given contexts."
  def by_user_and_contexts_query(user, :all) do
    from t in UserToken, where: t.user_id == ^user.id
  end

  def by_user_and_contexts_query(user, [_ | _] = contexts) do
    from t in UserToken, where: t.user_id == ^user.id and t.context in ^contexts
  end
end
