defmodule AOC.Day5 do
  def part_1() do
    input =
      File.read!("data/day_5_1.txt")
      |> String.split()
      |> Enum.map(fn op -> String.replace(op, ["[", "]"], "") end)
      |> Enum.map(&parse_instruction/1)

    1..3
    |> Enum.reduce([], fn len, acc ->
      acc ++ permutations(input, len)
    end)
    |> Enum.map(fn ops ->
      ops
      |> Enum.reduce(0, fn op, acc -> perform(acc, op) end)
    end)
    |> Enum.uniq()
    |> Enum.sum()
  end

  def part_2() do
    instructions =
      File.read!("data/day_5_1.txt")
      |> String.split()
      |> Enum.map(fn op -> String.replace(op, ["[", "]"], "") end)
      |> Enum.map(&parse_instruction/1)

    initial_state = %{
      visited: MapSet.new([0]),
      candidates: MapSet.new([0])
    }

    [0]
    |> Stream.cycle()
    |> Enum.reduce_while(initial_state, fn _zero, state ->
      new_results =
        Enum.flat_map(instructions, fn op ->
          Enum.map(state.candidates, &perform(&1, op))
        end)
        |> Enum.reject(&(&1 > 9999))
        |> MapSet.new()

      new_visited = MapSet.union(state.visited, state.candidates)
      new_candidates = MapSet.difference(new_results, new_visited)

      new_state = %{
        visited: new_visited,
        candidates: new_candidates
      }

      if Enum.any?(new_state.candidates) do
        {:cont, new_state}
      else
        {:halt, new_state}
      end
    end)
    |> Map.get(:visited)
    |> Enum.sum()
  end

  defp perform(0, {:append, int}), do: int

  defp perform(result, {:append, int}) do
    result
    |> Integer.digits()
    |> List.insert_at(-1, int)
    |> Integer.undigits()
  end

  defp perform(0, {:mult, _}), do: 0
  defp perform(result, {:mult, int}), do: result * int

  defp perform(result, {:div, int}), do: div(result, int)

  defp perform(result, {:replace, a, b}) do
    result
    |> Integer.digits()
    |> Enum.map(fn
      ^a -> b
      x -> x
    end)
    |> Integer.undigits()
  end

  defp perform(result, :oct) do
    result
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  defp perform(result, :bksp) when result < 10, do: 0

  defp perform(result, :bksp) do
    result
    |> Integer.digits()
    |> List.delete_at(-1)
    |> Integer.undigits()
  end

  defp parse_instruction(op) do
    cond do
      op == "oct" ->
        :oct

      op == "bksp" ->
        :bksp

      String.starts_with?(op, ["*", "/"]) ->
        num =
          op
          |> String.replace(["*", "/"], "")
          |> String.to_integer()

        action =
          String.at(op, 0)
          |> case do
            "*" -> :mult
            "/" -> :div
          end

        {action, num}

      String.contains?(op, "->") ->
        [from, to] =
          op
          |> String.split("->")
          |> Enum.map(fn n -> String.to_integer(n) end)

        {:replace, from, to}

      true ->
        {:append, String.to_integer(op)}
    end
  end

  defp permutations(_, 0), do: [[]]

  defp permutations(list, n) do
    for item <- list,
        rest <- permutations(list, n - 1),
        do: [item | rest]
  end
end
