import advent
import gleam/int
import gleam/list
import gleam/option
import gleam/string
import utils/structures/range.{type Range}

pub fn day() {
  advent.Day(
    day: 11,
    parse:,
    part_a:,
    expected_a: option.Some(11_308_179),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(195_379_483_428_990),
    wrong_answers_b: [],
  )
}

pub type Instruction {
  Instruction(Operation, Condition)
}

pub type Operation {
  Add(Int)
  Subtract(Int)
}

pub type Condition {
  Always
  LessThan(Int)
  GreaterThan(Int)
}

fn part_a(input) {
  list.fold(input, 2026, run_instruction)
}

fn run_instruction(acc: Int, instruction: Instruction) -> Int {
  let Instruction(operation, condition) = instruction
  case condition {
    Always -> apply_operation(acc, operation)
    LessThan(m) if acc < m -> apply_operation(acc, operation)
    GreaterThan(m) if acc > m -> apply_operation(acc, operation)
    LessThan(_) | GreaterThan(_) -> acc
  }
}

fn apply_operation(acc: Int, operation: Operation) -> Int {
  case operation {
    Add(n) -> acc + n
    Subtract(n) -> n - acc
  }
}

fn part_b(instructions) {
  list.reverse(instructions)
  |> list.fold([range.new(2026, 2026)], fn(expected, instruction) {
    list.flat_map(expected, ranges(producing: _, with: instruction))
  })
  |> range.merge_all
  |> list.fold(0, fn(size, range) { size + range.size(range) })
}

fn ranges(
  producing wanted: Range,
  with instruction: Instruction,
) -> List(Range) {
  let Instruction(operation, condition) = instruction

  // We start by reversing the base operation to find what range could have
  // produced the current range.
  let previous = case operation {
    Add(n) -> range.translate(wanted, -n)
    Subtract(n) -> range.mirror(range.translate(wanted, -n))
  }

  case condition {
    Always ->
      // The entirety of previous is mapped to wanted.
      [previous]

    LessThan(m) ->
      range.merge(
        // Only the portion "< m" in previous will be mapped to wanted.
        range.keep_less(previous, than: m),
        // The portion ">= m" in wanted will be mapped to itself.
        range.remove_less(wanted, than: m),
      )

    GreaterThan(m) ->
      range.merge(
        // Only the portion "> m" in previous will be mapped to wanted.
        range.keep_greater(previous, than: m),
        // The portion "<= m" in wanted will be mapped to itself.
        range.remove_greater(wanted, than: m),
      )
  }
}

fn parse(input) {
  string.trim(input)
  |> string.split(on: "\n")
  |> list.map(fn(line) {
    case string.split(line, on: " ") {
      ["acc", "=", "acc", "+", x] -> {
        let assert Ok(x) = int.parse(x)
        Instruction(Add(x), Always)
      }
      ["acc", "=", "acc", "+", x, "if", "acc", "<", y] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        Instruction(Add(x), LessThan(y))
      }
      ["acc", "=", "acc", "+", x, "if", "acc", ">", y] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        Instruction(Add(x), GreaterThan(y))
      }
      ["acc", "=", x, "-", "acc"] -> {
        let assert Ok(x) = int.parse(x)
        Instruction(Subtract(x), Always)
      }
      ["acc", "=", x, "-", "acc", "if", "acc", "<", y] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        Instruction(Subtract(x), LessThan(y))
      }
      ["acc", "=", x, "-", "acc", "if", "acc", ">", y] -> {
        let assert Ok(x) = int.parse(x)
        let assert Ok(y) = int.parse(y)
        Instruction(Subtract(x), GreaterThan(y))
      }
      _ -> panic
    }
  })
}
