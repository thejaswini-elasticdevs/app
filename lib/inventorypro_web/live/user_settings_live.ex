defmodule InventoryproWeb.UserSettingsLive do
  @moduledoc "Account settings for activated authentication."
  use InventoryproWeb, :live_view

  import InventoryproWeb.AppComponents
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
    <.shell current_user={@current_user} flash={@flash}>
      <div class="mx-auto max-w-3xl space-y-6">
        <section class="rounded-3xl bg-[#064e3b] p-6 text-white sm:p-8">
          <p class="text-xs font-medium uppercase tracking-[0.18em] text-[#bbf7d0]">Account settings</p>
          <h1 class="mt-3 text-4xl font-light tracking-[-0.9px]">Profile and password</h1>
          <p class="mt-3 text-white/70">Keep your InventoryPro identity current for alerts, approvals and role access.</p>
        </section>

        <div class="grid gap-6 lg:grid-cols-2">
          <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <h2 class="text-2xl font-light tracking-[-0.4px]">Profile</h2>
            <.form for={@profile_form} phx-submit="save_profile" class="mt-5 space-y-4">
              <.input field={@profile_form[:name]} type="text" label="Name" />
              <button type="submit" class="app-btn app-btn-primary rounded-full">Save profile</button>
            </.form>
          </section>

          <section class="rounded-2xl border border-[#e3e8ee] bg-white p-6 shadow-sm">
            <h2 class="text-2xl font-light tracking-[-0.4px]">Change password</h2>
            <.form for={@password_form} phx-submit="save_password" class="mt-5 space-y-4">
              <.input name="current_password" value="" type="password" label="Current password" required />
              <.input field={@password_form[:password]} type="password" label="New password" required />
              <.input field={@password_form[:password_confirmation]} type="password" label="Confirm new password" required />
              <button type="submit" class="app-btn app-btn-primary rounded-full">Update password</button>
            </.form>
          </section>
        </div>
      </div>
    </.shell>
    """
  end
end
