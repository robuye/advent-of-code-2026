defmodule AOC.Day10 do
  def part_1() do
    inputs =
      File.read!("data/day_10_1.txt")
      |> String.split("\n\n", trim: true)
      |> Enum.map(fn region ->
        region
        |> String.split("\n", trim: true)
        |> Enum.with_index()
        |> Enum.flat_map(fn {line, y} ->
          line
          |> String.graphemes()
          |> Enum.with_index()
          |> Enum.map(fn {ch, x} ->
            {{x, y}, ch}
          end)
        end)
        |> Map.new()
      end)

    inputs
    |> Enum.map(fn input ->
      start_at =
        input
        |> Enum.filter(fn {_, ch} -> ch == "@" end)

      start_at
      |> Enum.map(fn {{x1, y1}, _} ->
        initial_state = %{
          start_at: {x1, y1},
          ends_at: nil,
          input: input,
          queue: [{x1, y1, 0}],
          visited: %{},
          steps: 0
        }

        traverse(initial_state)
        |> Map.delete(:input)
      end)
      |> Enum.map(fn state ->
        state.visited[state.ends_at]
      end)
      |> Enum.sum()
    end)
    |> Enum.product()
  end

  defp traverse(state) when state.queue == [], do: state

  defp traverse(state) do
    [next | rest] = state.queue

    {nx, ny, ncost} = next

    nch = state.input[{nx, ny}]

    new_visited = Map.put(state.visited, {nx, ny}, ncost)

    new_candidates =
      [
        {nx - 1, ny},
        {nx + 1, ny},
        {nx, ny - 1},
        {nx, ny + 1}
      ]
      |> Enum.map(fn {cx, cy} -> {cx, cy, state.input[{cx, cy}]} end)
      |> Enum.filter(fn {_, _, ch} -> ch in [".", "S"] end)
      |> Enum.map(fn {cx, cy, _} -> {cx, cy, ncost + 1} end)
      |> Enum.reject(fn {cx, cy, _} ->
        Enum.any?(state.queue, fn {qx, qy, _} -> {qx, qy} == {cx, cy} end)
      end)
      |> Enum.reject(fn {cx, cy, _} ->
        Map.has_key?(state.visited, {cx, cy})
      end)

    new_state = %{
      state
      | queue: rest ++ new_candidates,
        visited: new_visited,
        steps: state.steps + 1
    }

    if nch == "S" do
      %{new_state | ends_at: {nx, ny}}
    else
      traverse(new_state)
    end
  end
end
