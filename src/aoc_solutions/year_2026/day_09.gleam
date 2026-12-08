import advent
import gleam/dict.{type Dict}
import gleam/list
import gleam/option
import utils/point.{type Point, Point}

pub fn day() {
  advent.Day(
    day: 09,
    parse:,
    part_a:,
    expected_a: option.Some(7_983_854_902),
    wrong_answers_a: [6_338_683_339],
    part_b:,
    expected_b: option.Some(8_670_422_589),
    wrong_answers_b: [7_983_854_902],
  )
}

pub type Tile {
  Fixed(one: Direction, other: Direction)
  Broken(where_it_can_go: List(Direction))
}

pub type Direction {
  Top
  Bottom
  Left
  Right
}

fn opposite(direction: Direction) -> Direction {
  case direction {
    Top -> Bottom
    Bottom -> Top
    Left -> Right
    Right -> Left
  }
}

fn move_to_direction(point: Point, direction: Direction) -> Point {
  let Point(x:, y:) = point
  case direction {
    Top -> Point(x, y - 1)
    Bottom -> Point(x, y + 1)
    Left -> Point(x - 1, y)
    Right -> Point(x + 1, y)
  }
}

fn part_a(grid: Dict(Point, Tile)) -> Int {
  apply_until_stable(grid, step(_, False))
  |> cost
}

fn part_b(grid: Dict(Point, Tile)) -> Int {
  apply_until_stable(grid, step(_, True))
  |> cost
}

/// Goes over all the broken points in the mainboard, updating it at each step
/// with the value returned from the given function.
/// The function will be passed all the broken tiles with their position, one
/// by one.
fn fold_broken_tiles(
  mainboard: Dict(Point, Tile),
  function: fn(Dict(Point, Tile), Point, List(Direction)) -> Dict(Point, Tile),
) -> Dict(Point, Tile) {
  dict.fold(mainboard, mainboard, fn(mainboard, point, tile) {
    case tile {
      Fixed(..) -> mainboard
      Broken(where_it_can_go:) -> function(mainboard, point, where_it_can_go)
    }
  })
}

fn step(
  mainboard: Dict(Point, Tile),
  try_fill_everything: Bool,
) -> Dict(Point, Tile) {
  use mainboard, point, where_it_can_go <- fold_broken_tiles(mainboard)

  // We start by updating the directions where the point can go by removing
  // the ones that are ruled out by its neighbours.
  let where_it_can_go =
    list.filter(where_it_can_go, keeping: fn(direction) {
      let neighbour = move_to_direction(point, direction)
      tile_allows_connection(mainboard, neighbour, from: direction)
    })

  // Then we also get all the direction we can go to, where the tile is also
  // fixed.
  let where_it_can_go_and_is_fixed =
    list.filter(where_it_can_go, keeping: fn(direction) {
      let neighbour = move_to_direction(point, direction)
      is_fixed(mainboard, neighbour)
    })

  case where_it_can_go, where_it_can_go_and_is_fixed {
    // If there's only one direction where we can go then we're out of luck,
    // it means this grid can't be solved. All the fixed tiles must be connected
    // to other two!
    [_], _ | [], _ -> panic as "unsolvable grid"

    // If there's only two directions left where we can go, or we have exactly
    // two fixed neighbours. It means we have to be fixed connecting those!
    [one, other], _ | _, [one, other] ->
      dict.insert(mainboard, point, Fixed(one, other))

    // If we have to try and fill everything it gets really hard.
    // Here we use a simple enough euristic that works with todays problem.
    //
    // If we have only one fixed tile next to us we try and follow the circuit
    // that starts from it and see where it leads us.
    // If it brings us back to a neighbour of the current tile we know we can't
    // go down that path or we'd be forming a small loop!
    //
    //   A ──╮    For example here if we follow the path going right of A
    //   x   │    we arrive at x. So now we know we can connect A down or it
    //   ╰───╯    would form a closed loop with this circuit!
    //
    where_it_can_go, [circuit_direction] if try_fill_everything -> {
      let circuit_end = circuit_broken_end(mainboard, point, circuit_direction)
      let where_it_can_go =
        list.filter(where_it_can_go, keeping: fn(direction) {
          move_to_direction(point, direction) != circuit_end
        })
      dict.insert(mainboard, point, Broken(where_it_can_go))
    }

    // Otherwise it's still broken, we just update its directions.
    _, _ -> dict.insert(mainboard, point, Broken(where_it_can_go))
  }
}

fn apply_until_stable(state: a, function: fn(a) -> a) -> a {
  let new = function(state)
  case new == state {
    False -> apply_until_stable(new, function)
    True -> new
  }
}

fn circuit_broken_end(
  mainboard: Dict(Point, Tile),
  point: Point,
  where_to_go_next: Direction,
) -> Point {
  let next = move_to_direction(point, where_to_go_next)
  let coming_from = opposite(where_to_go_next)
  case dict.get(mainboard, next) {
    Ok(Fixed(one, other)) | Ok(Fixed(other, one)) if one == coming_from ->
      circuit_broken_end(mainboard, next, other)
    Ok(Fixed(..)) | Error(_) | Ok(Broken(_)) -> next
  }
}

fn is_fixed(grid: Dict(Point, Tile), tile: Point) -> Bool {
  case dict.get(grid, tile) {
    Error(_) | Ok(Broken(_)) -> False
    Ok(Fixed(_, _)) -> True
  }
}

fn tile_allows_connection(
  mainboard: Dict(Point, Tile),
  tile: Point,
  from direction: Direction,
) -> Bool {
  case dict.get(mainboard, tile) {
    Ok(Fixed(a, b)) -> a == opposite(direction) || b == opposite(direction)
    Ok(Broken(where_it_can_go:)) ->
      list.contains(where_it_can_go, opposite(direction))
    Error(_) -> False
  }
}

fn cost(mainboard: Dict(Point, Tile)) -> Int {
  dict.fold(mainboard, 0, fn(cost, point, tile) {
    let tile_cost = case tile {
      Fixed(Top, Bottom) -> 2
      Fixed(Left, Right) -> 3
      Fixed(Right, Bottom) -> 5
      Fixed(Left, Bottom) -> 7
      Fixed(Right, Top) -> 11
      Fixed(Left, Top) -> 13
      Fixed(_, _) -> panic as "invalid fixed directions"
      Broken(_) -> 0
    }
    cost + tile_cost * { 1 + point.y + point.x * 1000 }
  })
}

fn parse(input: String) -> Dict(Point, Tile) {
  parse_loop(input, dict.new(), 0, 0)
}

fn parse_loop(
  input: String,
  mainboard: Dict(Point, Tile),
  x: Int,
  y: Int,
) -> Dict(Point, Tile) {
  let point = Point(x, y)
  case input {
    "." <> rest ->
      dict.insert(mainboard, point, Broken([Left, Right, Top, Bottom]))
      |> parse_loop(rest, _, x + 1, y)
    "J" <> rest ->
      dict.insert(mainboard, point, Fixed(Left, Top))
      |> parse_loop(rest, _, x + 1, y)
    "L" <> rest ->
      dict.insert(mainboard, point, Fixed(Right, Top))
      |> parse_loop(rest, _, x + 1, y)
    "F" <> rest ->
      dict.insert(mainboard, point, Fixed(Right, Bottom))
      |> parse_loop(rest, _, x + 1, y)
    "7" <> rest ->
      dict.insert(mainboard, point, Fixed(Left, Bottom))
      |> parse_loop(rest, _, x + 1, y)
    "-" <> rest ->
      dict.insert(mainboard, point, Fixed(Left, Right))
      |> parse_loop(rest, _, x + 1, y)
    "|" <> rest ->
      dict.insert(mainboard, point, Fixed(Top, Bottom))
      |> parse_loop(rest, _, x + 1, y)
    "#" <> rest -> parse_loop(rest, mainboard, x + 1, y)
    "\n" <> rest -> parse_loop(rest, mainboard, 0, y + 1)
    _ -> mainboard
  }
}
