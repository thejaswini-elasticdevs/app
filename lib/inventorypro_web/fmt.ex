defmodule InventoryproWeb.Fmt do
  @moduledoc """
  Pre-embedded (dormant) display formatting — dates, times, relative time,
  money, numbers (thousands), and durations. Every app rebuilds these; just
  call them (e.g. `Fmt.date(@post.inserted_at)`, `Fmt.money(@product.price)`).
  All formatters return "" for nil so templates never crash on empty data.
  """

  @months {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}

  @doc ~s|A date like "Jun 18, 2026". Accepts Date / DateTime / NaiveDateTime / nil.|
  def date(nil), do: ""
  def date(%Date{} = d), do: "#{elem(@months, d.month - 1)} #{d.day}, #{d.year}"
  def date(%DateTime{} = dt), do: date(DateTime.to_date(dt))
  def date(%NaiveDateTime{} = dt), do: date(NaiveDateTime.to_date(dt))

  @doc ~s|A date+time like "Jun 18, 2026 · 3:04 PM".|
  def datetime(nil), do: ""
  def datetime(%DateTime{} = dt), do: "#{date(dt)} · #{time(dt)}"
  def datetime(%NaiveDateTime{} = dt), do: "#{date(dt)} · #{time(dt)}"

  @doc ~s|A 12-hour time like "3:04 PM".|
  def time(nil), do: ""

  def time(%{hour: h, minute: m}) do
    {h12, ampm} =
      cond do
        h == 0 -> {12, "AM"}
        h < 12 -> {h, "AM"}
        h == 12 -> {12, "PM"}
        true -> {h - 12, "PM"}
      end

    "#{h12}:#{pad(m)} #{ampm}"
  end

  @doc ~s|Relative time like "just now", "5m ago", "3h ago", "2d ago", else the date.|
  def relative(nil), do: ""

  def relative(%DateTime{} = dt) do
    diff = DateTime.diff(DateTime.utc_now(), dt, :second)

    cond do
      diff < 0 -> date(dt)
      diff < 60 -> "just now"
      diff < 3600 -> "#{div(diff, 60)}m ago"
      diff < 86_400 -> "#{div(diff, 3600)}h ago"
      diff < 2_592_000 -> "#{div(diff, 86_400)}d ago"
      true -> date(dt)
    end
  end

  def relative(%NaiveDateTime{} = dt),
    do: relative(DateTime.from_naive!(dt, "Etc/UTC"))

  @doc ~s|Money like "$1,234.50". Accepts a number or Decimal; default symbol "$".|
  def money(amount, symbol \\ "$")
  def money(nil, _symbol), do: ""

  def money(%Decimal{} = amount, symbol),
    do: money(Decimal.to_float(amount), symbol)

  def money(amount, symbol) when is_number(amount) do
    cents = round(abs(amount) * 100)
    whole = div(cents, 100)
    frac = rem(cents, 100)
    sign = if amount < 0, do: "-", else: ""
    "#{sign}#{symbol}#{thousands(whole)}.#{pad(frac)}"
  end

  @doc ~s|An integer with thousands separators, like "1,234,567".|
  def number(nil), do: ""
  def number(n) when is_integer(n), do: thousands(n)
  def number(n) when is_float(n), do: thousands(round(n))

  @doc ~s|A duration from seconds, like "2h 15m", "45m", "30s".|
  def duration(nil), do: ""

  def duration(seconds) when is_integer(seconds) and seconds >= 0 do
    h = div(seconds, 3600)
    m = div(rem(seconds, 3600), 60)

    cond do
      h > 0 -> "#{h}h #{m}m"
      m > 0 -> "#{m}m"
      true -> "#{seconds}s"
    end
  end

  def duration(_), do: ""

  # ── internals ──
  defp pad(n) when n < 10, do: "0#{n}"
  defp pad(n), do: "#{n}"

  defp thousands(int) when is_integer(int) do
    sign = if int < 0, do: "-", else: ""

    grouped =
      int
      |> abs()
      |> Integer.to_string()
      |> String.graphemes()
      |> Enum.reverse()
      |> Enum.chunk_every(3)
      |> Enum.map_join(",", &(&1 |> Enum.reverse() |> Enum.join()))
      |> String.reverse()

    sign <> grouped
  end
end
