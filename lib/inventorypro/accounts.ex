defmodule Inventorypro.Accounts do
  @moduledoc """
  The Accounts context — email + password authentication.

  PRE-EMBEDDED (dormant) feature: ships working in the golden template. Apps
  activate it (nav + route gating + restyle) rather than regenerating it. There
  is NO email delivery anywhere here.
  """
  import Ecto.Query, warn: false
  alias Inventorypro.Repo
  alias Inventorypro.Accounts.{User, UserToken}

  ## Lookups

  def get_user!(id), do: Repo.get!(User, id)

  def get_user_by_email(email) when is_binary(email),
    do: Repo.get_by(User, email: email)

  @doc "Returns the user if email + password match, else nil (timing-safe)."
  def get_user_by_email_and_password(email, password)
      when is_binary(email) and is_binary(password) do
    user = get_user_by_email(email)
    if User.valid_password?(user, password), do: user
  end

  @doc "Lists all users, newest first."
  def list_users do
    Repo.all(from u in User, order_by: [desc: u.inserted_at])
  end

  ## Registration

  @doc """
  Registers a user. The FIRST user to register becomes an admin (handy default
  for internal tools); everyone after is a regular user. Apps can override the
  role afterwards.
  """
  def register_user(attrs) do
    role = if Repo.aggregate(User, :count) == 0, do: "admin", else: "user"

    %User{}
    |> User.registration_changeset(attrs)
    |> Ecto.Changeset.put_change(:role, role)
    |> Repo.insert()
  end

  def change_user_registration(%User{} = user, attrs \\ %{}) do
    User.registration_changeset(user, attrs, hash_password: false, validate_unique: false)
  end

  ## Profile + password

  def change_user_profile(%User{} = user, attrs \\ %{}),
    do: User.profile_changeset(user, attrs)

  def update_user_profile(%User{} = user, attrs) do
    user |> User.profile_changeset(attrs) |> Repo.update()
  end

  def change_user_password(%User{} = user, attrs \\ %{}) do
    User.password_changeset(user, attrs, hash_password: false)
  end

  @doc "Updates the password, verifying the current password first."
  def update_user_password(%User{} = user, current_password, attrs) do
    changeset =
      user
      |> User.password_changeset(attrs)
      |> validate_current_password(user, current_password)

    with {:ok, user} <- Repo.update(changeset) do
      # Invalidate all existing sessions after a password change.
      Repo.delete_all(UserToken.by_user_and_contexts_query(user, :all))
      {:ok, user}
    end
  end

  defp validate_current_password(changeset, user, password) do
    if User.valid_password?(user, password || "") do
      changeset
    else
      Ecto.Changeset.add_error(changeset, :current_password, "is not valid")
    end
  end

  @doc "Admin-side update of role/name (used by the admin user-management feature)."
  def admin_update_user(%User{} = user, attrs) do
    user
    |> Ecto.Changeset.cast(attrs, [:role, :name])
    |> Ecto.Changeset.validate_inclusion(:role, ["user", "admin", "manager", "warehouse_staff"])
    |> Repo.update()
  end

  ## Session tokens

  def generate_user_session_token(user) do
    {token, user_token} = UserToken.build_session_token(user)
    Repo.insert!(user_token)
    token
  end

  def get_user_by_session_token(token) do
    {:ok, query} = UserToken.verify_session_token_query(token)
    Repo.one(query)
  end

  def delete_user_session_token(token) do
    Repo.delete_all(UserToken.by_token_and_context_query(token, "session"))
    :ok
  end
end
