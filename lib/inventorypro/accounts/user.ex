defmodule Inventorypro.Accounts.User do
  @moduledoc """
  The user schema for email + password authentication.

  PRE-EMBEDDED (dormant) feature. Ships with the golden template, compiles, and
  works out of the box — but is not surfaced (no nav links, no route gating)
  until an app activates it. Email-only-as-identifier: there is NO email
  delivery (no confirmation, reset, or magic link), so it never depends on a
  mailer. `name` is optional and `role` defaults to "user".
  """
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "users" do
    field :email, :string
    field :name, :string
    field :role, :string, default: "user"
    field :password, :string, virtual: true, redact: true
    field :hashed_password, :string, redact: true

    timestamps(type: :utc_datetime)
  end

  @doc """
  A changeset for registering a user (email + password, optional name).

  `validate_email`/`validate_password` enforce the rules; passwords are hashed
  with bcrypt unless `hash_password: false` is passed (used by tests/forms).
  """
  def registration_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email, :password, :name])
    |> validate_email(opts)
    |> validate_password(opts)
    |> validate_length(:name, max: 160)
  end

  defp validate_email(changeset, opts) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/,
      message: "must be a valid email address"
    )
    |> validate_length(:email, max: 160)
    |> maybe_validate_unique_email(opts)
  end

  defp validate_password(changeset, opts) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 8, max: 72)
    |> maybe_hash_password(opts)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  defp maybe_validate_unique_email(changeset, opts) do
    if Keyword.get(opts, :validate_unique, true) do
      changeset
      |> unsafe_validate_unique(:email, Inventorypro.Repo)
      |> unique_constraint(:email)
    else
      changeset
    end
  end

  @doc "A changeset for changing the password."
  def password_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "does not match password")
    |> validate_password(opts)
  end

  @doc "A changeset for an app to update profile fields (name)."
  def profile_changeset(user, attrs) do
    user
    |> cast(attrs, [:name])
    |> validate_length(:name, max: 160)
  end

  @doc """
  Verifies the password against the stored bcrypt hash. Runs a dummy check when
  there is no user, to avoid leaking which emails exist via timing.
  """
  def valid_password?(%Inventorypro.Accounts.User{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Bcrypt.verify_pass(password, hashed_password)
  end

  def valid_password?(_, _) do
    Bcrypt.no_user_verify()
    false
  end
end
