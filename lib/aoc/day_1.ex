defmodule AOC.Day1 do
  def part_1() do
    File.read!("data/day_1_1.txt")
    |> String.split("\n", trim: true)
    |> Enum.group_by(& &1)
    |> Enum.map(fn {k, v} -> {String.to_integer(k), length(v)} end)
    |> Enum.sort_by(fn {_k, v} -> v end, :desc)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product()
  end

  def part_2() do
    File.read!("data/day_1_1.txt")
    |> String.split("\n", trim: true)
    |> Enum.group_by(& &1)
    |> Enum.map(fn {k, v} -> {String.to_integer(k), length(v)} end)
    |> Enum.sort_by(fn {_k, v} -> v end, :asc)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product()
  end
end
