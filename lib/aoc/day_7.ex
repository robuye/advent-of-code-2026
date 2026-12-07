defmodule AOC.Day7 do
  def part_1() do
    input =
      File.read!("data/day_7_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        cond do
          String.match?(line, ~r/is at/) ->
            Regex.named_captures(~r/^(?<a>[A-Z]+) is at (?<x>\d+),(?<y>\d+)$/, line)
            |> Map.new(fn {k, v} -> {String.to_atom(k), v} end)
            |> Map.update!(:x, &String.to_integer/1)
            |> Map.update!(:y, &String.to_integer/1)
            |> Map.put(:kind, :is_at)

          String.match?(line, ~r/from/) ->
            Regex.named_captures(
              ~r/^(?<a>[A-Z]+) is (?<x>(-|\+)\d+),(?<y>(-|\+)\d+) from (?<b>[A-Z]+)$/,
              line
            )
            |> Map.new(fn {k, v} -> {String.to_atom(k), v} end)
            |> Map.update!(:x, &String.to_integer/1)
            |> Map.update!(:y, &String.to_integer/1)
            |> Map.put(:kind, :offset)

          String.match?(line, ~r/between/) ->
            Regex.named_captures(
              ~r/^(?<a>[A-Z]+) is between (?<b>[A-Z]+) and (?<c>[A-Z]+)$/,
              line
            )
            |> Map.new(fn {k, v} -> {String.to_atom(k), v} end)
            |> Map.put(:kind, :between)

          true ->
            line
        end
      end)
      |> Map.new(fn item -> {item.a, item} end)

    input
    |> get_coordinates("SHOVEL")
    |> Map.take([:x, :y])
  end

  def get_coordinates(input, code) do
    input
    |> Map.get(code)
    |> case do
      %{kind: :offset} = item ->
        b = get_coordinates(input, item.b)

        x = b.x + item.x
        y = b.y + item.y

        %{a: item.a, x: x, y: y, kind: :is_at}

      %{kind: :between} = item ->
        b = get_coordinates(input, item.b)
        c = get_coordinates(input, item.c)

        x = trunc(Enum.min([b.x, c.x]) + abs(b.x - c.x) / 2)
        y = trunc(Enum.min([b.y, c.y]) + abs(b.y - c.y) / 2)

        %{a: item.a, x: x, y: y, kind: :is_at}

      x ->
        x
    end
  end
end
