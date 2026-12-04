import advent
import gleam/list
import gleam/option

pub fn day() -> advent.Day(List(List(Letter)), Int, Int) {
  advent.Day(
    day: 04,
    parse:,
    part_a:,
    expected_a: option.Some(7973),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(1919),
    wrong_answers_b: [],
  )
}

pub type Letter {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
  Unknown
}

fn part_a(input: List(List(Letter))) -> Int {
  list.fold(input, 0, fn(sum, barcode) { sum + shortest_repeat_length(barcode) })
}

fn part_b(input: List(List(Letter))) -> Int {
  part_a([list.flatten(input)])
}

fn shortest_repeat_length(barcode: List(Letter)) -> Int {
  shortest_repeat_length_loop(barcode, 1)
}

fn shortest_repeat_length_loop(barcode: List(Letter), len: Int) -> Int {
  let #(repeat, rest) = list.split(barcode, len)
  case overlaps(rest, repeat, []) {
    False -> shortest_repeat_length_loop(barcode, len + 1)
    True -> len
  }
}

fn overlaps(
  barcode: List(Letter),
  repeat: List(Letter),
  updated_repeat: List(Letter),
) -> Bool {
  case repeat, barcode {
    // If the barcode is over we're done! We know the two things overlap!
    _, [] -> True

    // If the current repeat is finished we start over with the new repeat
    // updated with the constraints we've discovered from the previous run of
    // it.
    [], [_, ..] -> overlaps(barcode, list.reverse(updated_repeat), [])

    // A letter in the repeat always overlaps with an unknown letter in the
    // barcode without adding further constraints.
    [first, ..repeat], [Unknown, ..barcode] ->
      overlaps(barcode, repeat, [first, ..updated_repeat])

    // In order to overlap an unknown letter in the repeat must match with the
    // overlapping letter in the barcode: we update the repeat with this
    // knowledge.
    [Unknown, ..repeat], [letter, ..barcode] ->
      overlaps(barcode, repeat, [letter, ..updated_repeat])

    // Finally two letters overlap if they're the same
    [one, ..repeat], [other, ..barcode] ->
      one == other && overlaps(barcode, repeat, [one, ..updated_repeat])
  }
}

fn parse(input: String) -> List(List(Letter)) {
  parse_loop(input, [], [])
}

fn parse_loop(
  input: String,
  barcode: List(Letter),
  barcodes: List(List(Letter)),
) -> List(List(Letter)) {
  case input {
    "r" <> rest -> parse_loop(rest, [Red, ..barcode], barcodes)
    "o" <> rest -> parse_loop(rest, [Orange, ..barcode], barcodes)
    "y" <> rest -> parse_loop(rest, [Yellow, ..barcode], barcodes)
    "g" <> rest -> parse_loop(rest, [Green, ..barcode], barcodes)
    "b" <> rest -> parse_loop(rest, [Blue, ..barcode], barcodes)
    "v" <> rest -> parse_loop(rest, [Violet, ..barcode], barcodes)
    "?" <> rest -> parse_loop(rest, [Unknown, ..barcode], barcodes)
    "\n" <> rest -> parse_loop(rest, [], [list.reverse(barcode), ..barcodes])
    _ -> list.reverse(barcodes)
  }
}
