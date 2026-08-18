defmodule InventoryproWeb.Layouts do
  @moduledoc false
  use InventoryproWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil

  # LiveView layout: Phoenix passes the rendered view as @inner_content.
  # Do NOT declare slot :inner_block or use render_slot(@inner_block) here —
  # this function is called by Phoenix LiveView internally, not as a component.
  def app(assigns) do
    ~H"""
    {@inner_content}
    <.flash_group flash={@flash} />
    """
  end
end
