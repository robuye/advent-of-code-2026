defmodule AOC.Day2 do
  def part_1() do
    input =
      File.read!("data/day_2_1.txt")
      |> String.trim()
      |> String.graphemes()

    initial_state = %{
      steps: 0,
      position: "r",
      cache: %{}
    }

    Enum.reduce(input, initial_state, fn next, state ->
      {distance, cache} = get_distance({state.position, next}, state.cache)

      %{
        steps: state.steps + distance,
        position: next,
        cache: cache
      }
    end)
    |> Map.get(:steps)
  end

  def part_2() do
    input =
      File.read!("data/day_2_1.txt")
      |> String.trim()
      |> String.graphemes()

    input_tokens =
      input
      |> Enum.group_by(& &1)
      |> Map.new(fn {k, v} -> {k, length(v)} end)

    initial_state = %{
      program: [],
      tokens: input_tokens,
      position: "r",
      cache: %{}
    }

    new_program =
      Enum.reduce(input, initial_state, fn _next, state ->
        candidates = Map.keys(state.tokens)

        %{position: next_token, cache: cache} =
          Enum.reduce(
            candidates,
            %{position: nil, distance: 0, cache: state.cache},
            fn next, acc ->
              {next_distance, next_cache} = get_distance({state.position, next}, acc.cache)

              if next_distance > acc.distance do
                %{acc | position: next, distance: next_distance, cache: next_cache}
              else
                %{acc | cache: next_cache}
              end
            end
          )

        new_tokens =
          state.tokens
          |> Map.update!(next_token, &(&1 - 1))
          |> Map.reject(fn {_, val} -> val == 0 end)

        %{
          program: state.program ++ [next_token],
          tokens: new_tokens,
          position: next_token,
          cache: cache
        }
      end)
      |> Map.get(:program)

    initial_state = %{
      steps: 0,
      position: "r",
      cache: %{}
    }

    Enum.reduce(new_program, initial_state, fn next, state ->
      {distance, cache} = get_distance({state.position, next}, state.cache)

      %{
        steps: state.steps + distance,
        position: next,
        cache: cache
      }
    end)
    |> Map.get(:steps)
  end

  defp get_distance(pair, cache) when is_map_key(cache, pair) do
    {cache[pair], cache}
  end

  defp get_distance({from, to}, cache) do
    waypoints =
      "roygbv"
      |> String.graphemes()
      |> Stream.cycle()
      |> Stream.drop(1)

    start_idx =
      waypoints
      |> Enum.find_index(&(&1 == from))

    waypoints =
      waypoints
      |> Stream.drop(start_idx + 1)

    distance =
      waypoints
      |> Enum.find_index(&(&1 == to))
      |> Kernel.+(1)

    new_cache =
      cache
      |> Map.put({from, to}, distance)

    {distance, new_cache}
  end
end
