import gleam/int
import gleam/list
import gleam/order

/// A range of numbers.
///
pub opaque type Range {
  Range(start: Int, end: Int)
  Empty
}

pub type Union {
  /// The two ranges could be merged into a single range because they were
  /// overlapping.
  Single(range: Range)
  /// The two ranges couldn't be merged into a single one because they were
  /// not overlapping.
  Disconnected(Range, Range)
}

/// Creates an empty range.
///
pub fn empty() -> Range {
  Empty
}

/// Creates a new range going from start to end (both ends are included).
/// If the start is greater than the end, then the range will be empty!
///
pub fn new(start: Int, end: Int) -> Range {
  case start > end {
    True -> Empty
    False -> Range(start, end)
  }
}

/// Moves the range ends by the given quantity:
///
/// ```gleam
/// assert range.new(2, 5)
///   == range.new(1, 4)
///   |> range.translate(by: 1)
/// ```
///
pub fn translate(range: Range, by n: Int) -> Range {
  case range {
    Range(start:, end:) -> Range(start + n, end + n)
    Empty -> Empty
  }
}

/// This mirrors the range over the origin.
///
/// ```gleam
/// assert range.mirror(range.new(1, 2)) == range.new(-2, -1)
/// ```
///
pub fn mirror(range: Range) -> Range {
  case range {
    Empty -> Empty
    Range(start:, end:) -> Range(end * -1, start * -1)
  }
}

/// Only keep numbers in this range that are less than or equal to the given
/// one.
///
/// ```gleam
/// assert range.new(10, 20)
///   == range.new(10, 100)
///   |> range.remove_greater(than: 20)
///
/// assert range.new(10, 100)
///   == range.new(10, 100)
///   |> range.remove_greater(than: 150)
///
/// assert range.empty()
///   == range.new(10, 100)
///   |> range.remove_greater(than: 5)
/// ```
///
pub fn remove_greater(range: Range, than n: Int) -> Range {
  case range {
    Empty -> Empty
    Range(start, _) if n < start -> Empty
    Range(start, end) -> Range(start, int.min(end, n))
  }
}

pub fn remove_less(range: Range, than n: Int) -> Range {
  case range {
    Empty -> Empty
    Range(_, end) if n > end -> Empty
    Range(start, end) -> Range(int.max(start, n), end)
  }
}

pub fn keep_less(range: Range, than n: Int) -> Range {
  case range {
    Empty -> Empty
    Range(start, _) if n <= start -> Empty
    Range(start, end) -> Range(start, int.min(end, n - 1))
  }
}

pub fn keep_greater(range: Range, than n: Int) -> Range {
  case range {
    Empty -> Empty
    Range(_, end) if n >= end -> Empty
    Range(start, end) -> Range(int.max(start, n + 1), end)
  }
}

/// Returns the number of integers inside this range.
///
/// ```gleam
/// assert 1 == range.size(range.new(2026, 2026))
/// assert 2 == range.size(range.new(2026, 2027))
/// ```
///
pub fn size(range: Range) -> Int {
  case range {
    Range(start:, end:) -> end - start + 1
    Empty -> 0
  }
}

/// This merges two ranges together, either reducing both to a single range
/// (if they are overlapping), or returning the two ranges in order if they
/// are not and can't produce a single range.
pub fn merge(a: Range, b: Range) -> List(Range) {
  let #(a, b) = case compare(a, b) {
    order.Lt -> #(a, b)
    order.Eq -> #(a, b)
    order.Gt -> #(b, a)
  }

  case a, b {
    Empty, other | other, Empty -> [other]
    Range(..), Range(..) if b.start <= a.end + 1 -> [Range(a.start, b.end)]
    Range(..), Range(..) -> [a, b]
  }
}

/// This merges all ranges in the given list, merging all ranges that are
/// overlapping so it will keep as few ranges as possible.
///
pub fn merge_all(ranges: List(Range)) -> List(Range) {
  case list.sort(ranges, compare) {
    [range, ..rest] -> merge_all_loop(range, rest, [])
    [] -> []
  }
}

fn merge_all_loop(
  current: Range,
  ranges: List(Range),
  acc: List(Range),
) -> List(Range) {
  case ranges {
    [] -> [current, ..acc]
    [range, ..ranges] ->
      case merge(current, range) {
        [range] -> merge_all_loop(range, ranges, acc)
        [a, b] -> merge_all_loop(b, ranges, [a, ..acc])
        _ -> acc
      }
  }
}

/// Compares two ranges: "a" is smaller than "b" if it starts before it.
/// If two ranges start at the same point the smaller one is the one that ends
/// first.
/// An empty range is always smaller than a non empty range.
///
fn compare(a: Range, b: Range) -> order.Order {
  case a, b {
    Empty, Empty -> order.Eq
    Empty, _ -> order.Lt
    _, Empty -> order.Gt

    Range(..), Range(..) if a.start < b.start -> order.Lt
    Range(..), Range(..) if a.start > b.start -> order.Gt
    Range(..), Range(..) if a.end < b.end -> order.Lt
    Range(..), Range(..) if a.end > b.end -> order.Gt
    Range(..), Range(..) -> order.Eq
  }
}
