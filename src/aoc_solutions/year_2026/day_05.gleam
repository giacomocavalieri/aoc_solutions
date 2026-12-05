import advent
import gleam/int
import gleam/list
import gleam/option
import gleam/set.{type Set}
import utils/extra/int_extra
import utils/extra/list_extra

pub fn day() {
  advent.Day(
    day: 05,
    parse:,
    part_a:,
    expected_a: option.Some(16_122),
    wrong_answers_a: [646, 1512],
    part_b:,
    expected_b: option.Some(41_730_060),
    wrong_answers_b: [],
  )
}

pub type Button {
  Replace(Int, Int)
  Digit(Int)
  Times(Int)
  Div(Int)
  Bksp
  Oct
}

fn part_a(buttons) {
  list.flatten([
    list_extra.cross_product(list.repeat(buttons, 3)),
    list_extra.cross_product(list.repeat(buttons, 2)),
    list.map(buttons, list.wrap),
    [],
  ])
  |> list.map(list.fold(_, 0, press))
  |> list.unique
  |> int.sum
}

fn press(display: Int, button: Button) -> Int {
  case button {
    Replace(digit, replacement) ->
      int_extra.replace(display, digit, replacement)
    Digit(digit) -> display * 10 + digit
    Times(n) -> display * n
    Div(n) -> display / n
    Oct -> int_extra.to_octal(display)
    Bksp -> display / 10
  }
}

fn part_b(buttons) {
  reachable_numbers(from: [0], reached: set.new(), given: buttons)
  |> set.fold(0, int.add)
}

fn reachable_numbers(
  from displays: List(Int),
  reached reached: Set(Int),
  given buttons: List(Button),
) {
  case displays {
    [] -> reached
    [number, ..rest] -> {
      let reached = set.insert(reached, number)

      buttons
      |> list.map(press(number, _))
      |> list.filter(keeping: fn(number) { number <= 9999 })
      |> list.filter(keeping: fn(number) { !set.contains(reached, number) })
      |> list.append(rest)
      |> reachable_numbers(reached:, given: buttons)
    }
  }
}

fn parse(input) {
  parse_loop(input, [])
}

fn parse_loop(input: String, buttons: List(Button)) -> List(Button) {
  case input {
    " " <> rest -> parse_loop(rest, buttons)
    "[oct]" <> rest -> parse_loop(rest, [Oct, ..buttons])
    "[bksp]" <> rest -> parse_loop(rest, [Bksp, ..buttons])
    "[*" <> rest -> parse_digit(rest, buttons, Times)
    "[/" <> rest -> parse_digit(rest, buttons, Div)
    "[0->" <> rest -> parse_digit(rest, buttons, Replace(0, _))
    "[1->" <> rest -> parse_digit(rest, buttons, Replace(1, _))
    "[2->" <> rest -> parse_digit(rest, buttons, Replace(2, _))
    "[3->" <> rest -> parse_digit(rest, buttons, Replace(3, _))
    "[4->" <> rest -> parse_digit(rest, buttons, Replace(4, _))
    "[5->" <> rest -> parse_digit(rest, buttons, Replace(5, _))
    "[6->" <> rest -> parse_digit(rest, buttons, Replace(6, _))
    "[7->" <> rest -> parse_digit(rest, buttons, Replace(7, _))
    "[8->" <> rest -> parse_digit(rest, buttons, Replace(8, _))
    "[9->" <> rest -> parse_digit(rest, buttons, Replace(9, _))
    "[" <> rest -> parse_digit(rest, buttons, Digit)
    _ -> buttons
  }
}

fn parse_digit(
  rest: String,
  buttons: List(Button),
  make_button: fn(Int) -> Button,
) -> List(Button) {
  case rest {
    "0]" <> rest -> parse_loop(rest, [make_button(0), ..buttons])
    "1]" <> rest -> parse_loop(rest, [make_button(1), ..buttons])
    "2]" <> rest -> parse_loop(rest, [make_button(2), ..buttons])
    "3]" <> rest -> parse_loop(rest, [make_button(3), ..buttons])
    "4]" <> rest -> parse_loop(rest, [make_button(4), ..buttons])
    "5]" <> rest -> parse_loop(rest, [make_button(5), ..buttons])
    "6]" <> rest -> parse_loop(rest, [make_button(6), ..buttons])
    "7]" <> rest -> parse_loop(rest, [make_button(7), ..buttons])
    "8]" <> rest -> parse_loop(rest, [make_button(8), ..buttons])
    "9]" <> rest -> parse_loop(rest, [make_button(9), ..buttons])
    _ -> panic as { "unexpected input: " <> rest }
  }
}
