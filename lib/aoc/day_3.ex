defmodule AOC.Day3 do
  def part_1() do
    input =
      File.read!("data/day_3_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.map(&String.graphemes/1)

    input
    |> Enum.with_index()
    |> Enum.reduce(0, fn {row, y}, total ->
      row
      |> Enum.with_index()
      |> Enum.reduce(0, fn {ch, x}, acc ->
        if ch == "#" do
          row
          |> Enum.with_index()
          |> Enum.drop(x + 1)
          |> Enum.filter(&(elem(&1, 0) == "#"))
          |> Enum.map(fn {_ch, x2} -> x2 end)
          |> Enum.map(fn x2 ->
            distance = x2 - x
            y2 = y + distance

            other_row = Enum.at(input, y2, [])
            p3 = Enum.at(other_row, x2)
            p4 = Enum.at(other_row, x)

            if(p3 == "#" and p4 == "#", do: 1, else: 0)
          end)
          |> case do
            [] -> 0
            vals -> Enum.sum(vals)
          end
          |> Kernel.+(acc)
        else
          acc
        end
      end)
      |> Kernel.+(total)
    end)
  end

  def part_2() do
    input =
      File.read!("data/day_3_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, y} ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.map(fn {ch, x} -> {{x, y}, ch} end)
      end)
      |> Enum.filter(fn {_, ch} -> ch == "#" end)
      |> Enum.map(fn {k, _} -> k end)

    input
    |> Enum.reduce(0, fn {x1, y1}, total ->
      input
      |> Enum.filter(fn {cx, cy} -> cx > x1 and cy >= y1 end)
      |> Enum.map(fn {x2, y2} ->
        distance_x = x2 - x1
        distance_y = y2 - y1

        x3 = x2 - distance_y
        y3 = y2 + distance_x
        p3 = {x3, y3}

        x4 = x1 - distance_y
        y4 = y1 + distance_x
        p4 = {x4, y4}

        if(p3 in input and p4 in input, do: 1, else: 0)
      end)
      |> case do
        [] -> 0
        vals -> Enum.sum(vals)
      end
      |> Kernel.+(total)
    end)
  end
end
