defmodule Inventorypro.Repo do
  use Ecto.Repo,
    otp_app: :inventorypro,
    adapter: Ecto.Adapters.Postgres
end
