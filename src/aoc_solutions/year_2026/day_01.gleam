import advent
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option

pub fn day() {
  advent.Day(
    day: 01,
    parse:,
    part_a:,
    expected_a: option.Some(206_750_750),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(25_145_320),
    wrong_answers_b: [],
  )
}

fn part_a(ids: List(Int)) -> Int {
  count(ids)
  |> dict.to_list
  |> list.sort(fn(one, other) { int.compare(other.1, one.1) })
  |> list.take(3)
  |> list.fold(1, fn(product, pair) {
    let #(id, _frequency) = pair
    product * id
  })
}

fn part_b(ids: List(Int)) -> Int {
  count(ids)
  |> dict.to_list
  |> list.sort(fn(one, other) { int.compare(one.1, other.1) })
  |> list.take(3)
  |> list.fold(1, fn(product, pair) {
    let #(id, _frequency) = pair
    product * id
  })
}

fn count(list: List(a)) -> Dict(a, Int) {
  list.fold(list, dict.new(), fn(acc, item) {
    dict.upsert(acc, item, fn(count) { option.unwrap(count, 0) + 1 })
  })
}

fn parse(input: String) -> List(Int) {
  parse_loop(input, 0, [])
}

fn parse_loop(input: String, number: Int, numbers: List(Int)) -> List(Int) {
  case input {
    "0" <> rest -> parse_loop(rest, number * 10 + 0, numbers)
    "1" <> rest -> parse_loop(rest, number * 10 + 1, numbers)
    "2" <> rest -> parse_loop(rest, number * 10 + 2, numbers)
    "3" <> rest -> parse_loop(rest, number * 10 + 3, numbers)
    "4" <> rest -> parse_loop(rest, number * 10 + 4, numbers)
    "5" <> rest -> parse_loop(rest, number * 10 + 5, numbers)
    "6" <> rest -> parse_loop(rest, number * 10 + 6, numbers)
    "7" <> rest -> parse_loop(rest, number * 10 + 7, numbers)
    "8" <> rest -> parse_loop(rest, number * 10 + 8, numbers)
    "9" <> rest -> parse_loop(rest, number * 10 + 9, numbers)
    "\n" <> rest -> parse_loop(rest, 0, [number, ..numbers])
    _ -> numbers
  }
}
