import advent
import aoc_solutions/year_2026/day_01
import utils/advent_util

pub fn main() -> Nil {
  advent.year(2026)
  |> advent.timed
  |> advent_util.download_if_token
  |> advent.add_day(day_01.day())
  |> advent.add_padding_days(up_to: 12)
  |> advent.run
}
