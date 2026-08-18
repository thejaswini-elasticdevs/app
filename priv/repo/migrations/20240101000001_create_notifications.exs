defmodule Inventorypro.Repo.Migrations.CreateNotifications do
  use Ecto.Migration

  @moduledoc """
  Pre-embedded in-app notifications table. Runs on every deploy so the feature
  works out of the box; the table stays empty for apps that don't use it.
  """

  def change do
    create table(:notifications, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :title, :string, null: false
      add :body, :text
      add :type, :string, null: false, default: "info"
      add :url, :string
      add :read_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create index(:notifications, [:user_id])
    create index(:notifications, [:user_id, :read_at])
  end
end
