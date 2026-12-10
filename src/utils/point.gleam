import gleam/int

pub type Point {
  Point(x: Int, y: Int)
}

/// The manhattan distance between two points
pub fn manhattan(point: Point, other: Point) -> Int {
  int.absolute_value(point.x - other.x) + int.absolute_value(point.y - other.y)
}

pub fn neighbours(of point: Point) -> List(Point) {
  let Point(x:, y:) = point
  [
    Point(x - 1, y - 1),
    Point(x, y - 1),
    Point(x + 1, y - 1),
    Point(x - 1, y),
    Point(x + 1, y),
    Point(x - 1, y + 1),
    Point(x, y + 1),
    Point(x + 1, y + 1),
  ]
}

pub fn orthogonal_neighbours(of point: Point) -> List(Point) {
  let Point(x:, y:) = point
  [
    Point(x, y - 1),
    Point(x, y + 1),
    Point(x - 1, y),
    Point(x + 1, y),
  ]
}

pub fn middle_point(one: Point, other: Point) -> Point {
  Point(x: { one.x + other.x } / 2, y: { one.y + other.y } / 2)
}

pub fn translate(one: Point, by other: Point) -> Point {
  Point(x: one.x + other.x, y: one.y + other.y)
}
