import advent
import gleam/dict
import gleam/float
import gleam/int
import gleam/option
import gleam/string

pub fn day() {
  advent.Day(
    day: 08,
    parse:,
    part_a:,
    expected_a: option.Some("ckscvtksgnvtkwks"),
    wrong_answers_a: ["kscvtksgnvtkwksc"],
    part_b:,
    expected_b: option.Some("kwcgnvvcsgnvtkwc"),
    wrong_answers_b: ["kwcgnvvcsgnvtkwcg"],
  )
}

pub type Password {
  Password(seed: String, start: Int, length: Int)
}

fn part_a(input: Password) {
  let Password(seed:, start:, length:) = input

  int.range(start, start + length, #("", dict.new()), fn(acc, i) {
    let #(message, cache) = acc
    let #(letter, cache) = letter(i, seed, cache)
    #(message <> letter, cache)
  }).0
}

fn part_b(input) {
  Password(..input, start: input.start + 100_000_000_000_000)
  |> part_a
}

fn triangle(n: Int) -> Int {
  let n = int.to_float(n)
  let assert Ok(sqrt) = float.square_root(2.0 *. n +. 0.25)
  float.truncate(float.ceiling(sqrt -. 0.5))
}

fn letter(
  at index: Int,
  from seed: String,
  cache index_to_letter: dict.Dict(Int, String),
) -> #(String, dict.Dict(Int, String)) {
  let seed_size = string.code_unit_size(seed)
  case dict.get(index_to_letter, index) {
    // The result was cached, no need to do the whole thing.
    Ok(letter) -> #(letter, index_to_letter)

    // We're inside the seed, no need to make complex computations: get the
    // letter at the given position (and cache the result).
    Error(_) if index <= seed_size -> {
      let letter = string.slice(seed, index - 1, 1)
      #(letter, dict.insert(index_to_letter, index, letter))
    }

    // And now for the tricky bit.
    Error(_) -> {
      let step = step_where_letter_was_generated(index, seed)

      // This tells us the index of the letter among the ones it was copied from
      // to produce step k.
      //
      //     abcde a cb edc aedc
      //                    ^ this one was the fourth (= 4)
      //                     ^ this one was the third (= 3)
      //
      let relative_index_in_copied_range =
        total_letters_after_step(step, seed) - index

      // Now that's just a relative index, but we can tell were it is in the
      // string: the step k copies k letters starting from the k-th one!
      // To make the relative index absolute we just have to add k:
      let index = step + relative_index_in_copied_range

      // Now we've reduced the problem to finding the letter corresponding to
      // a previous one. We keep going until we reach the seed.
      letter(at: index, from: seed, cache: index_to_letter)
    }
  }
}

fn step_where_letter_was_generated(index: Int, seed: String) {
  let seed_length = string.code_unit_size(seed)
  case index >= seed_length {
    True -> triangle(index - seed_length)
    False -> 0
  }
}

fn total_letters_after_step(step: Int, seed: String) -> Int {
  string.code_unit_size(seed) + { step * { step + 1 } / 2 }
}

fn parse(input) -> Password {
  let assert [
    "Seed: " <> seed,
    "Password start: " <> start,
    "Password length: " <> length,
    "",
  ] = string.split(input, on: "\n")
  let assert Ok(start) = int.parse(start)
  let assert Ok(length) = int.parse(length)
  Password(seed:, start:, length:)
}
