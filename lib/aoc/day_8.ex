defmodule AOC.Day8 do
  def part_1() do
    input =
      File.read!("data/day_8_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.map(fn
        "Seed: " <> seed -> {:seed, seed}
        "Password start: " <> n -> {:start_at, String.to_integer(n)}
        "Password length: " <> n -> {:length, String.to_integer(n)}
      end)
      |> Map.new()

    result =
      0..59
      |> Enum.reduce_while(input, fn cursor, acc ->
        if String.length(acc.seed) >= acc.start_at + acc.length do
          {:halt, acc}
        else
          new_slice =
            String.slice(acc.seed, cursor, cursor + 1)
            |> String.reverse()

          new_seed = acc.seed <> new_slice

          {:cont, %{acc | seed: new_seed}}
        end
      end)

    String.slice(result.seed, result.start_at - 1, result.length)
  end
end
