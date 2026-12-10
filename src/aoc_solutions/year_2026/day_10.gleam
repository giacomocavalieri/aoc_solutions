import advent
import gleam/bool
import gleam/dict.{type Dict}
import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/option
import gleam/set.{type Set}
import gleam/string
import utils/point.{type Point, Point}
import utils/structures/pairing_heap.{type PairingHeap}

pub fn day() {
  advent.Day(
    day: 10,
    parse:,
    part_a:,
    expected_a: option.Some(47_145_369_600),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(1_107_025_500),
    wrong_answers_b: [1_172_102_932],
  )
}

pub type Region {
  Region(cells: Set(Point), robots: List(Point), shelters: List(Point))
}

fn part_a(regions: List(Region)) -> Int {
  list.map(regions, fn(region) {
    let distances = distances_from_shelters(region)
    list.filter_map(region.robots, dict.get(distances, _))
    |> int.sum
  })
  |> int.product
}

fn distances_from_shelters(region: Region) -> Dict(Point, Int) {
  // We start from the shelter nodes and visit all nodes at distance 1, then
  // those at distance 2, etc. etc.
  // As we do that we annotate the distance so that at the end we will know how
  // far each point is from the closest shelter.
  list.fold(region.shelters, pairing_heap.new(int.compare), fn(shelters, point) {
    pairing_heap.insert(shelters, 0, point)
  })
  |> distances_from_shelters_loop(region, dict.new())
}

fn distances_from_shelters_loop(
  frontier: PairingHeap(Int, Point),
  region: Region,
  distances: Dict(Point, Int),
) -> Dict(Point, Int) {
  case pairing_heap.split_min(frontier) {
    Error(_) -> distances
    Ok(#(steps, point, frontier)) -> {
      let distances = dict.insert(distances, point, steps)

      point.orthogonal_neighbours(point)
      |> list.filter(keeping: fn(point) { set.contains(region.cells, point) })
      |> list.filter(keeping: fn(point) { !dict.has_key(distances, point) })
      |> list.fold(frontier, fn(frontier, point) {
        pairing_heap.insert(frontier, steps + 1, point)
      })
      |> distances_from_shelters_loop(region, distances)
    }
  }
}

fn part_b(regions: List(Region)) -> Int {
  let self = process.new_subject()

  // Solving each region in parallel cuts runtime in half on my machine!
  list.map(regions, fn(region) {
    use <- process.spawn
    process.send(self, minimum_broadcast_steps(region))
  })
  |> list.map(fn(_) { process.receive_forever(self) })
  |> int.product
}

fn minimum_broadcast_steps(region: Region) -> Int {
  let distances_from_shelters = distances_from_shelters(region)
  let assert Ok(cost) =
    list.filter_map(region.robots, dict.get(distances_from_shelters, _))
    |> list.reduce(int.max)

  pairing_heap.new(int.compare)
  |> pairing_heap.insert(cost, #(0, region.robots))
  |> minimum_broadcast_steps_loop(region, set.new(), distances_from_shelters)
}

fn minimum_broadcast_steps_loop(
  frontier: PairingHeap(Int, #(Int, List(Point))),
  region: Region,
  visited: Set(List(Point)),
  distances_from_shelters: Dict(Point, Int),
) -> Int {
  // This implements the A* algorithm as I understood it.

  // We start by taking the most promising point off the frontier.
  // The one with the lowest associated cost.
  // Mind you: the cost is not the number of steps; it is something to tell us
  // what to explore next.
  let assert Ok(#(_steps_lower_bound, #(steps, robots), frontier)) =
    pairing_heap.split_min(frontier)
    as "explored frontier and found no way of moving all robots to a shleter"

  // If all the robots are in the shelter we're done, we've found our solution!
  let robots_in_shelters = list.all(robots, list.contains(region.shelters, _))
  use <- bool.guard(when: robots_in_shelters, return: steps)

  // We keep track of the states we've visited, we don't want to end up in a
  // loop.
  let visited = set.insert(visited, robots)

  // Now if the current position is not our solution we try and move to all the
  // other ones. That is we try and broadcast the commands left, right, up, or
  // down. These are gonna be added to the frontier.
  [
    list.map(robots, try_translate(region, _, Point(-1, 0))),
    list.map(robots, try_translate(region, _, Point(1, 0))),
    list.map(robots, try_translate(region, _, Point(0, -1))),
    list.map(robots, try_translate(region, _, Point(0, 1))),
  ]
  |> list.filter(keeping: fn(robots) { !set.contains(visited, robots) })
  |> list.fold(frontier, fn(frontier, robots) {
    // From a given configuration we know that to get all robots to a shelter we
    // can't take less steps than what the robot farthest from its shelter will
    // take following the perfect path.
    //
    // If a robot is 5 moves away from the shelter, and all other ones are 1
    // move away we will have to take at least 5 moves to get all robots to a
    // shelter.
    let assert Ok(minimum_steps_to_get_to_shelter) =
      list.filter_map(robots, dict.get(distances_from_shelters, _))
      |> list.reduce(int.max)

    // So the estimated cost is given by the steps we've taken so far, plus the
    // minimum number of steps to get to a shelter.
    // We know this configuration can't take less than that.
    // In turn we'll explore configurations that are estimated to take the least
    // number of steps popping off the pairing heap.
    let steps_lower_bound = steps + 1 + minimum_steps_to_get_to_shelter
    pairing_heap.insert(frontier, steps_lower_bound, #(steps + 1, robots))
  })
  |> minimum_broadcast_steps_loop(region, visited, distances_from_shelters)
}

fn try_translate(region: Region, point: Point, by delta: Point) -> Point {
  let new = point.translate(point, delta)
  case set.contains(region.cells, new) {
    True -> new
    False -> point
  }
}

fn parse(input: String) -> List(Region) {
  string.split(string.trim(input), "\n\n")
  |> list.map(parse_region)
}

fn parse_region(string: String) -> Region {
  parse_region_loop(string, 0, 0, set.new(), [], [])
}

fn parse_region_loop(
  region: String,
  x: Int,
  y: Int,
  cells: Set(Point),
  robots: List(Point),
  shelters: List(Point),
) -> Region {
  let point = Point(x, y)
  case region {
    "." <> rest -> {
      let cells = set.insert(cells, point)
      parse_region_loop(rest, x + 1, y, cells, robots, shelters)
    }
    "#" <> rest -> parse_region_loop(rest, x + 1, y, cells, robots, shelters)
    "S" <> rest -> {
      let cells = set.insert(cells, point)
      parse_region_loop(rest, x + 1, y, cells, robots, [point, ..shelters])
    }
    "@" <> rest -> {
      let cells = set.insert(cells, point)
      parse_region_loop(rest, x + 1, y, cells, [point, ..robots], shelters)
    }
    "\n" <> rest -> parse_region_loop(rest, 0, y + 1, cells, robots, shelters)
    _ -> Region(cells:, robots:, shelters:)
  }
}
