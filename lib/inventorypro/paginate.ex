defmodule Inventorypro.Paginate do
  @moduledoc """
  Pre-embedded (dormant) Ecto query helpers — pagination, case-insensitive search
  across fields, and sorting. Pure functions: dormant simply means nothing calls
  them yet. To ACTIVATE, pipe your context queries through them, e.g.:

      Product
      |> Paginate.search([:name, :description], params["q"])
      |> Paginate.sort(:inserted_at, :desc)
      |> Paginate.paginate(params["page"])
      |> Repo.all()
  """
  import Ecto.Query

  @doc "Limit/offset pagination (1-based page; default 20 per page)."
  def paginate(query, page, per_page \\ 20) do
    page = page |> to_int(1) |> max(1)
    per_page = per_page |> to_int(20) |> max(1)
    from(q in query, limit: ^per_page, offset: ^((page - 1) * per_page))
  end

  @doc "Total pages for a count + per_page."
  def total_pages(total_count, per_page \\ 20) when is_integer(total_count) do
    per_page = max(per_page, 1)
    max(ceil(total_count / per_page), 1)
  end

  @doc "Case-insensitive `ilike` search across the given fields. Blank term = no-op."
  def search(query, _fields, term) when term in [nil, ""], do: query

  def search(query, fields, term) do
    like = "%#{String.replace(term, ~r/[%_]/, "\\\\\\0")}%"

    Enum.reduce(fields, query, fn field, q ->
      or_where(q, [r], ilike(field(r, ^field), ^like))
    end)
  end

  @doc "Order by a field. Direction defaults to :asc; unknown directions fall back to :asc."
  def sort(query, field, dir \\ :asc)

  def sort(query, field, dir) when dir in [:asc, :desc],
    do: order_by(query, [r], [{^dir, field(r, ^field)}])

  def sort(query, field, _dir), do: order_by(query, [r], [{:asc, field(r, ^field)}])

  defp to_int(n, _default) when is_integer(n), do: n

  defp to_int(s, default) when is_binary(s) do
    case Integer.parse(s) do
      {n, _} -> n
      :error -> default
    end
  end

  defp to_int(_, default), do: default
end
