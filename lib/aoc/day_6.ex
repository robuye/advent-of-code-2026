defmodule AOC.Day6 do
  def part_1() do
    input =
      File.read!("data/day_6_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [light | rest] =
          line
          |> String.split("-")
          |> Enum.flat_map(&String.split(&1, ","))

        {light, rest}
      end)
      |> Enum.reduce(%{}, fn {light1, rest}, acc ->
        acc
        |> Map.put_new(light1, [])
        |> Map.update!(light1, &(&1 ++ rest))
        |> then(fn acc ->
          Enum.reduce(rest, acc, fn light2, acc ->
            acc
            |> Map.put_new(light2, [])
            |> Map.update!(light2, &(&1 ++ [light1]))
          end)
        end)
      end)

    corners =
      input
      |> Enum.filter(fn {_, conns} -> length(conns) == 2 end)
      |> Enum.map(fn {light, _} -> light end)

    distances =
      corners
      |> Enum.map(fn light ->
        traverse(%{
          steps: 0,
          visited: %{},
          queue: [{light, 0}],
          connections: input
        })
        |> Map.get(:visited)
      end)

    sweet_spot =
      hd(distances)
      |> Map.take(corners)
      |> Enum.map(&elem(&1, 1))
      |> Enum.max()
      |> div(2)

    distances
    |> Enum.map(fn items ->
      Enum.filter(items, fn {_item, d} -> d == sweet_spot end)
      |> MapSet.new()
    end)
    |> Enum.reduce(fn next, acc -> MapSet.intersection(acc, next) end)
    |> MapSet.to_list()
    |> hd()
    |> elem(0)
  end

  defp traverse(%{queue: []} = state), do: state

  defp traverse(state) do
    [{next, cost} | rest] = state.queue

    new_visited =
      state.visited
      |> Map.put_new(next, cost)

    next_connections =
      Map.fetch!(state.connections, next)
      |> Enum.reject(fn item ->
        Map.has_key?(state.visited, item) and cost >= state.visited[item]
      end)
      |> Enum.reject(fn item ->
        Enum.any?(rest, fn {queued_item, _} -> queued_item == item end)
      end)
      |> Enum.map(fn item -> {item, cost + 1} end)

    new_queue = rest ++ next_connections

    new_state = %{
      state
      | queue: new_queue,
        visited: new_visited,
        steps: state.steps + 1
    }

    traverse(new_state)
  end
end
