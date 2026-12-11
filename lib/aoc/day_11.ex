defmodule AOC.Day11 do
  def part_1() do
    input =
      File.read!("data/day_11_1.txt")
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [expr_str | if_str] = String.split(line, "if")

        expr =
          expr_str
          |> String.split("=")
          |> Enum.at(1)
          |> then(fn expr ->
            ~r/(?<lhs>-?[a-z0-9]+) (?<op>.) (?<rhs>-?[a-z0-9]+)/
            |> Regex.named_captures(expr)
          end)
          |> Enum.reject(fn {_k, v} -> v == "acc" end)
          |> Map.new(fn
            {"op", v} -> {:op, v}
            {k, v} -> {String.to_atom(k), String.to_integer(v)}
          end)

        if_cond =
          if_str
          |> Enum.at(0)
          |> case do
            nil ->
              %{op: nil, value: nil}

            full_str ->
              " acc " <> str = full_str
              {op, val_str} = String.split_at(str, 1)
              val = val_str |> String.trim() |> String.to_integer()
              %{op: op, value: val}
          end

        {expr, if_cond}
      end)

    input
    |> Enum.reduce(2026, fn {expr, if_cond}, acc ->
      if_result = eval_condition(if_cond, acc)

      expr_result =
        if if_result do
          eval_expression(expr, acc)
        else
          acc
        end

      expr_result
    end)
  end

  def eval_condition(%{op: nil}, _), do: true
  def eval_condition(%{op: ">", value: v}, acc), do: acc > v
  def eval_condition(%{op: "<", value: v}, acc), do: acc < v

  def eval_expression(%{op: "+"} = expr, acc) do
    expr =
      expr
      |> Map.put_new(:lhs, acc)
      |> Map.put_new(:rhs, acc)

    expr.lhs + expr.rhs
  end

  def eval_expression(%{op: "-"} = expr, acc) do
    expr =
      expr
      |> Map.put_new(:lhs, acc)
      |> Map.put_new(:rhs, acc)

    expr.lhs - expr.rhs
  end
end
