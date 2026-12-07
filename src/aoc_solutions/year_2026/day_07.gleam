import advent
import gleam/float
import gleam/int
import gleam/list
import gleam/option
import gleam/string
import iv
import splitter
import utils/point.{type Point, Point}
import utils/structures/equation.{type Equation}

pub fn day() {
  advent.Day(
    day: 07,
    parse:,
    part_a:,
    expected_a: option.Some(Point(11_800, 11_207)),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(Point(11_310, 17_924)),
    wrong_answers_b: [],
  )
}

fn part_a(equations) -> Point {
  solve(equations, "SHOVEL")
}

fn part_b(equations) -> Point {
  solve(equations, "X")
}

fn solve(equations: iv.Array(Equation(String)), node: String) -> Point {
  let assert Ok(#(x, y)) =
    equation.gaussian_elimination(equations)
    |> iv.find_map(fn(equation) {
      case equation.coefficient(equation, node) {
        1.0 -> Ok(equation.result)
        _ -> Error(Nil)
      }
    })

  Point(float.truncate(x), float.truncate(y))
}

fn parse(input: String) -> iv.Array(Equation(String)) {
  let newlines = splitter.new(["\n"])
  let spaces = splitter.new([" ", ","])

  string.trim_end(input)
  |> splitter.split_all(newlines, _)
  |> list.map(fn(line) {
    case splitter.split_all(spaces, line) {
      [subject, "is", "at", x, y] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        equation.from_list(#(int.to_float(x), int.to_float(y)), [
          #(1.0, subject),
        ])
      }

      [subject, "is", "between", one, "and", other] ->
        equation.from_list(#(0.0, 0.0), [
          #(2.0, subject),
          #(-1.0, one),
          #(-1.0, other),
        ])

      [subject, "is", x, y, "from", other] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        equation.from_list(#(int.to_float(x), int.to_float(y)), [
          #(1.0, subject),
          #(-1.0, other),
        ])
      }

      _ -> panic
    }
  })
  |> iv.from_list
}
