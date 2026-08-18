defmodule InventoryproWeb.UserSettingsLive do
  @moduledoc """
  Pre-embedded (dormant) account settings: edit profile (name) + change password.
  Lives at /users/settings behind authentication. Works out of the box; restyle
  to match the app on activation. Do NOT regenerate the Accounts backend.
  """
  use InventoryproWeb, :live_view

  alias Inventorypro.Accounts

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_user

    {:ok,
     socket
     |> assign(:profile_form, to_form(Accounts.change_user_profile(user)))
     |> assign(:password_form, to_form(Accounts.change_user_password(user)))}
  end

  @impl true
  def handle_event("save_profile", %{"user" => params}, socket) do
    case Accounts.update_user_profile(socket.assigns.current_user, params) do
      {:ok, user} ->
        {:noreply,
         socket
         |> assign(:current_user, user)
         |> assign(:profile_form, to_form(Accounts.change_user_profile(user)))
         |> put_flash(:info, "Profile updated.")}

      {:error, changeset} ->
        {:noreply, assign(socket, :profile_form, to_form(changeset))}
    end
  end

  def handle_event("save_password", %{"current_password" => current, "user" => params}, socket) do
    case Accounts.update_user_password(socket.assigns.current_user, current, params) do
      {:ok, _user} ->
        # Password change invalidates sessions — send them back to log in.
        {:noreply,
         socket
         |> put_flash(:info, "Password updated. Please log in again.")
         |> redirect(to: ~p"/users/log-in")}

      {:error, changeset} ->
        {:noreply, assign(socket, :password_form, to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-lg px-4 py-12">
      <.header>
        Account settings
        <:subtitle>Manage your profile and password.</:subtitle>
      </.header>

      <div class="app-card mt-6 p-6">
        <h2 class="text-base font-semibold">Profile</h2>
        <.form for={@profile_form} phx-submit="save_profile" class="mt-4">
          <.input field={@profile_form[:name]} type="text" label="Name" />
          <button type="submit" class="app-btn app-btn-primary mt-2">Save profile</button>
        </.form>
      </div>

      <div class="app-card mt-6 p-6">
        <h2 class="text-base font-semibold">Change password</h2>
        <.form for={@password_form} phx-submit="save_password" class="mt-4">
          <.input name="current_password" value="" type="password" label="Current password" required />
          <.input field={@password_form[:password]} type="password" label="New password" required />
          <.input
            field={@password_form[:password_confirmation]}
            type="password"
            label="Confirm new password"
            required
          />
          <button type="submit" class="app-btn app-btn-primary mt-2">Update password</button>
        </.form>
      </div>
    </div>
    """
  end
end
