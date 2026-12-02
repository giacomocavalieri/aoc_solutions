import advent
import gleam/list
import gleam/option
import gleam/set
import utils/extra/list_extra
import utils/point.{type Point, Point}

pub fn day() {
  advent.Day(
    day: 03,
    parse:,
    part_a:,
    expected_a: option.Some(277),
    wrong_answers_a: [48],
    part_b:,
    expected_b: option.Some(1103),
    wrong_answers_b: [2833, 968, 477],
  )
}

pub fn part_a(trees: List(Point)) -> Int {
  solve(trees, False)
}

fn part_b(trees: List(Point)) -> Int {
  solve(trees, True)
}

fn solve(trees: List(Point), allow_rotation: Bool) -> Int {
  let trees_set = set.from_list(trees)

  set.size({
    // Every possible pair of trees could be the edge of a square:
    use sets, a, b <- list_extra.fold_successive_pairs(trees, set.new())

    // We get the x and y movement to go from one to the other.
    let dx = b.x - a.x
    let dy = b.y - a.y

    // Then, considering "a" as top corner, we generate the other 2 points this
    // candidate square should have to be correct.
    let c = Point(x: b.x + dy, y: b.y - dx)
    let d = Point(x: a.x + dy, y: a.y - dx)

    // Finally we must make sure this is a valid square: all the points are
    // actual trees, it's not rotated (if rotation is not allowed), and the
    // edge doesn't have length zero!
    let edge_is_straight_line = dx == 0 || dy == 0
    case
      { allow_rotation || edge_is_straight_line }
      && set.contains(trees_set, c)
      && set.contains(trees_set, d)
    {
      True -> set.insert(sets, set.from_list([a, b, c, d]))
      False -> sets
    }
  })
}

pub fn parse(input: String) -> List(Point) {
  parse_loop(input, 0, 0, [])
}

fn parse_loop(
  input: String,
  x: Int,
  y: Int,
  trees: List(Point),
) -> List(Point) {
  case input {
    "." <> rest -> parse_loop(rest, x + 1, y, trees)
    "#" <> rest -> parse_loop(rest, x + 1, y, [Point(x:, y:), ..trees])
    "\n" <> rest -> parse_loop(rest, 0, y + 1, trees)
    _ -> list.reverse(trees)
  }
}
