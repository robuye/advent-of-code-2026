defmodule AOC.Day4 do
  def part_1() do
    File.read!("data/day_4_1.txt")
    |> String.split("\n", trim: true)
    |> Enum.map(&String.graphemes/1)
    |> Enum.map(fn pattern ->
      pattern_regex =
        pattern
        |> Enum.map(fn
          "?" -> "."
          chr -> chr
        end)
        |> Enum.join()
        |> Regex.compile!()

      1..length(pattern)
      |> Enum.reduce_while(nil, fn len, acc ->
        candidates =
          pattern
          |> Enum.uniq()
          |> Enum.reject(&(&1 == "?"))
          |> case do
            [] -> ["r"]
            colors -> colors
          end

        candidates
        |> permutations(len)
        |> Enum.find(fn code ->
          result =
            code
            |> Stream.cycle()
            |> Enum.take(length(pattern))
            |> Enum.join()

          Regex.match?(pattern_regex, result)
        end)
        |> case do
          nil -> {:cont, acc}
          itm -> {:halt, itm}
        end
      end)
    end)
    |> Enum.map(&length/1)
    |> Enum.sum()
  end

  defp permutations(_, 0), do: [[]]

  defp permutations(list, n) do
    for item <- list,
        rest <- permutations(list, n - 1),
        do: [item | rest]
  end
end
