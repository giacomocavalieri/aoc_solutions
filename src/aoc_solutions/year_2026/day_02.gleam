import advent
import gleam/list
import gleam/option

pub fn day() {
  advent.Day(
    day: 02,
    parse:,
    part_a:,
    expected_a: option.Some(3564),
    wrong_answers_a: [2268],
    part_b:,
    expected_b: option.Some(5713),
    wrong_answers_b: [],
  )
}

pub type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn part_a(waypoints: List(Waypoint)) -> Int {
  let #(_final_position, total_distance) =
    list.fold(waypoints, #(Red, 0), fn(acc, next) {
      let #(current, total_distance) = acc
      let total_distance = total_distance + distance(from: current, to: next)
      #(next, total_distance)
    })

  total_distance
}

fn part_b(input) {
  let #(r, o, y, g, b, v) = count(input)

  [
    list.repeat(Red, r),
    list.repeat(Violet, v),
    list.repeat(Blue, b),
    list.repeat(Green, g),
    list.repeat(Yellow, y),
    list.repeat(Orange, o),
  ]
  |> list.flatten
  |> part_a
}

fn count(input: List(Waypoint)) -> #(Int, Int, Int, Int, Int, Int) {
  count_loop(input, 0, 0, 0, 0, 0, 0)
}

fn count_loop(input, r, o, y, g, b, v) {
  case input {
    [] -> #(r, o, y, g, b, v)
    [Red, ..rest] -> count_loop(rest, r + 1, o, y, g, b, v)
    [Orange, ..rest] -> count_loop(rest, r, o + 1, y, g, b, v)
    [Yellow, ..rest] -> count_loop(rest, r, o, y + 1, g, b, v)
    [Green, ..rest] -> count_loop(rest, r, o, y, g + 1, b, v)
    [Blue, ..rest] -> count_loop(rest, r, o, y, g, b + 1, v)
    [Violet, ..rest] -> count_loop(rest, r, o, y, g, b, v + 1)
  }
}

fn parse(input) {
  parse_loop(input, [])
}

fn parse_loop(input: String, waypoints: List(Waypoint)) -> List(Waypoint) {
  case input {
    "r" <> rest -> parse_loop(rest, [Red, ..waypoints])
    "o" <> rest -> parse_loop(rest, [Orange, ..waypoints])
    "y" <> rest -> parse_loop(rest, [Yellow, ..waypoints])
    "g" <> rest -> parse_loop(rest, [Green, ..waypoints])
    "b" <> rest -> parse_loop(rest, [Blue, ..waypoints])
    "v" <> rest -> parse_loop(rest, [Violet, ..waypoints])
    _ -> list.reverse(waypoints)
  }
}

fn distance(from current: Waypoint, to next: Waypoint) -> Int {
  case current, next {
    Red, Red -> 6
    Red, Orange -> 1
    Red, Yellow -> 2
    Red, Green -> 3
    Red, Blue -> 4
    Red, Violet -> 5

    Orange, Red -> 5
    Orange, Orange -> 6
    Orange, Yellow -> 1
    Orange, Green -> 2
    Orange, Blue -> 3
    Orange, Violet -> 4

    Yellow, Red -> 4
    Yellow, Orange -> 5
    Yellow, Yellow -> 6
    Yellow, Green -> 1
    Yellow, Blue -> 2
    Yellow, Violet -> 3

    Green, Red -> 3
    Green, Orange -> 4
    Green, Yellow -> 5
    Green, Green -> 6
    Green, Blue -> 1
    Green, Violet -> 2

    Blue, Red -> 2
    Blue, Orange -> 3
    Blue, Yellow -> 4
    Blue, Green -> 5
    Blue, Blue -> 6
    Blue, Violet -> 1

    Violet, Red -> 1
    Violet, Orange -> 2
    Violet, Yellow -> 3
    Violet, Green -> 4
    Violet, Blue -> 5
    Violet, Violet -> 6
  }
}
