defmodule InventoryproWeb.Uploads do
  @moduledoc """
  Pre-embedded (dormant) file/image upload helper — consumes LiveView uploads to
  local disk (priv/static/uploads, served at /uploads/...) and returns their
  served URL paths. No external storage / keys. To ACTIVATE: in your LiveView
  `mount`, `allow_upload(socket, :photo, accept: ~w(.jpg .jpeg .png .webp), max_entries: 1)`,
  add a `<.live_file_input>` to the form, then on submit call
  `InventoryproWeb.Uploads.consume(socket, :photo)` and store the returned path(s) (e.g.
  on a `image_url` field). The `/uploads` static path is already served (see
  InventoryproWeb.static_paths/0). Do NOT regenerate this.
  """

  @doc """
  Consume all uploaded entries for `name`. Returns a list of served paths like
  `"/uploads/<uuid>.png"` (one per entry). Empty list if nothing was uploaded.
  """
  def consume(socket, name) do
    Phoenix.LiveView.consume_uploaded_entries(socket, name, fn %{path: tmp_path}, entry ->
      dir = upload_dir()
      File.mkdir_p!(dir)
      filename = "#{entry.uuid}#{Path.extname(entry.client_name || "")}"
      File.cp!(tmp_path, Path.join(dir, filename))
      {:ok, "/uploads/#{filename}"}
    end)
  end

  # Resolve the real priv/static/uploads dir in BOTH dev and a release. Plug.Static
  # serves from the same Application.app_dir(:inventorypro, "priv/static"), so writes here
  # are served at /uploads/<file>.
  defp upload_dir, do: Application.app_dir(:inventorypro, ["priv", "static", "uploads"])
end
