import advent
import gleam/deque.{type Deque}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import utils/point.{type Point, Point}

pub fn day() -> advent.Day(Dict(Int, List(Int)), Int, Point) {
  advent.Day(
    day: 06,
    parse:,
    part_a:,
    expected_a: option.Some(1500),
    wrong_answers_a: [],
    part_b:,
    expected_b: option.Some(Point(27, 44)),
    wrong_answers_b: [],
  )
}

fn part_a(graph: Dict(Int, List(Int))) -> Int {
  dict.fold(graph, deque.new(), fn(frontier, node, neighbours) {
    case neighbours {
      [_, _] | [_, _, _] -> deque.push_front(frontier, node)
      [_, _, _, _] -> frontier
      _ -> panic as "nodes should always have 2, 3, or 4 neighbours"
    }
  })
  |> shrink_loop(graph)
}

fn shrink_loop(frontier: Deque(Int), graph: Dict(Int, List(Int))) -> Int {
  case dict.size(graph) {
    1 -> {
      let assert [#(node, _)] = dict.to_list(graph)
      node
    }
    _ -> {
      let assert Ok(#(node, frontier)) = deque.pop_front(frontier)

      dict.get(graph, node)
      |> result.unwrap([])
      |> list.fold(frontier, deque.push_back)
      |> shrink_loop(dict.delete(graph, node))
    }
  }
}

fn part_b(graph: Dict(Int, List(Int))) -> Point {
  triangulate(2026, graph, [
    #(3, Point(56, 35)),
    #(2, Point(29, 59)),
    #(1, Point(47, 30)),
  ])
}

fn triangulate(
  point: Int,
  in graph: Dict(Int, List(Int)),
  knowing known: List(#(Int, Point)),
) -> Point {
  // We start by trying to triangulate the point.
  case try_triangulate(point, graph, known) {
    Ok(position) -> position
    Error(_) -> {
      // If it can't be triangulated, then we triangulate one point following
      // the last we've triangulated and try again.
      let assert [#(last, _), ..] = known
      let triangulated = triangulate_one(last + 1, in: graph, knowing: known)
      triangulate(point, in: graph, knowing: [triangulated, ..known])
    }
  }
}

fn triangulate_one(
  point: Int,
  in graph: Dict(Int, List(Int)),
  knowing known: List(#(Int, Point)),
) -> #(Int, Point) {
  case try_triangulate(point, in: graph, knowing: known) {
    Error(_) -> triangulate_one(point + 1, in: graph, knowing: known)
    Ok(position) -> #(point, position)
  }
}

fn try_triangulate(
  point: Int,
  in graph: Dict(Int, List(Int)),
  knowing known: List(#(Int, Point)),
) -> Result(Point, Nil) {
  // We start by getting how many steps we need to go from each of the known
  // points to the one we care about.
  let distances =
    list.map(known, fn(known) {
      let #(known_point, known_position) = known
      let assert Ok(steps) = minimum_steps(graph, from: known_point, to: point)
      #(known_position, steps)
    })

  // Then we try all coordinates in the plane and see which one(s) has the
  // correct distances corresponding to the point.
  let triangulated_positions =
    int.range(100, 0, [], fn(triangulated_positions, x) {
      int.range(100, 0, triangulated_positions, fn(triangulated_positions, y) {
        let has_correct_distances =
          list.all(distances, fn(point_and_distance) {
            let #(known_position, distance) = point_and_distance
            point.manhattan(Point(x, y), known_position) == distance
          })
        case has_correct_distances {
          True -> [Point(x, y), ..triangulated_positions]
          False -> triangulated_positions
        }
      })
    })

  // This might yield multiple points, this means that the known points are not
  // enough to uniquely triangulate the given point: we have to return an error!
  case triangulated_positions {
    [triangulated_position] -> Ok(triangulated_position)
    [] | [_, _, ..] -> Error(Nil)
  }
}

fn minimum_steps(
  in graph: Dict(Int, List(Int)),
  from start: Int,
  to destination: Int,
) -> Result(Int, Nil) {
  let frontier = deque.from_list([#(start, 0)])
  minimum_steps_loop(frontier, graph, destination)
}

fn minimum_steps_loop(
  frontier: Deque(#(Int, Int)),
  graph: Dict(Int, List(Int)),
  destination: Int,
) -> Result(Int, Nil) {
  case deque.pop_front(frontier) {
    Error(Nil) -> Error(Nil)
    Ok(#(#(node, distance), _)) if node == destination -> Ok(distance)
    Ok(#(#(node, distance), frontier)) ->
      dict.get(graph, node)
      |> result.unwrap([])
      |> list.fold(frontier, fn(frontier, node) {
        deque.push_back(frontier, #(node, distance + 1))
      })
      |> minimum_steps_loop(dict.delete(graph, node), destination)
  }
}

fn parse(input: String) -> Dict(Int, List(Int)) {
  parse_line_start(input, 0, dict.new())
}

fn parse_line_start(
  input: String,
  n: Int,
  graph: Dict(Int, List(Int)),
) -> Dict(Int, List(Int)) {
  case input {
    "0" <> rest -> parse_line_start(rest, n * 10 + 0, graph)
    "1" <> rest -> parse_line_start(rest, n * 10 + 1, graph)
    "2" <> rest -> parse_line_start(rest, n * 10 + 2, graph)
    "3" <> rest -> parse_line_start(rest, n * 10 + 3, graph)
    "4" <> rest -> parse_line_start(rest, n * 10 + 4, graph)
    "5" <> rest -> parse_line_start(rest, n * 10 + 5, graph)
    "6" <> rest -> parse_line_start(rest, n * 10 + 6, graph)
    "7" <> rest -> parse_line_start(rest, n * 10 + 7, graph)
    "8" <> rest -> parse_line_start(rest, n * 10 + 8, graph)
    "9" <> rest -> parse_line_start(rest, n * 10 + 9, graph)
    "-" <> rest -> parse_neighbours(rest, n, 0, graph)
    _ -> graph
  }
}

fn parse_neighbours(
  input: String,
  n: Int,
  m: Int,
  graph: Dict(Int, List(Int)),
) -> Dict(Int, List(Int)) {
  case input {
    "0" <> rest -> parse_neighbours(rest, n, m * 10 + 0, graph)
    "1" <> rest -> parse_neighbours(rest, n, m * 10 + 1, graph)
    "2" <> rest -> parse_neighbours(rest, n, m * 10 + 2, graph)
    "3" <> rest -> parse_neighbours(rest, n, m * 10 + 3, graph)
    "4" <> rest -> parse_neighbours(rest, n, m * 10 + 4, graph)
    "5" <> rest -> parse_neighbours(rest, n, m * 10 + 5, graph)
    "6" <> rest -> parse_neighbours(rest, n, m * 10 + 6, graph)
    "7" <> rest -> parse_neighbours(rest, n, m * 10 + 7, graph)
    "8" <> rest -> parse_neighbours(rest, n, m * 10 + 8, graph)
    "9" <> rest -> parse_neighbours(rest, n, m * 10 + 9, graph)
    "," <> rest -> parse_neighbours(rest, n, 0, add_edge(graph, n, m))
    "\n" <> rest -> parse_line_start(rest, 0, add_edge(graph, n, m))
    _ -> panic
  }
}

fn add_edge(
  graph: Dict(Int, List(Int)),
  from start: Int,
  to end: Int,
) -> Dict(Int, List(Int)) {
  graph
  |> dict.upsert(start, fn(neighbours) {
    [end, ..option.unwrap(neighbours, [])]
  })
  |> dict.upsert(end, fn(neighbours) {
    [start, ..option.unwrap(neighbours, [])]
  })
}
