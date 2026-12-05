import gleam/int
import gleam/list
import utils/extra/int_extra

pub fn count_digits_test() {
  assert 1 == int_extra.count_digits(0)
  assert 1 == int_extra.count_digits(1)
  assert 1 == int_extra.count_digits(2)
  assert 2 == int_extra.count_digits(10)
  assert 2 == int_extra.count_digits(11)
  assert 2 == int_extra.count_digits(19)
  assert 2 == int_extra.count_digits(99)
  assert 3 == int_extra.count_digits(100)
  assert 3 == int_extra.count_digits(-100)
}

pub fn numbers_test() {
  assert int_extra.numbers(sized: 0) == []
  assert int_extra.numbers(sized: 1) == [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
  assert int_extra.numbers(sized: 2) == int.range(99, 9, [], list.prepend)
}

pub fn repeat_test() {
  assert int_extra.repeat(1, times: 2) == 11
  assert int_extra.repeat(12, times: 3) == 121_212
  assert int_extra.repeat(123, times: 1) == 123
}

pub fn from_digits_test() {
  assert int_extra.from_digits([]) == 0
  assert int_extra.from_digits([1]) == 1
  assert int_extra.from_digits([1, 2, 3]) == 123
}

pub fn replace_digit_test() {
  assert int_extra.replace(in: 1231, digit: 1, with: 9) == 9239
  assert int_extra.replace(in: 111, digit: 2, with: 9) == 111
  assert int_extra.replace(in: 1020, digit: 2, with: 6) == 1060
}

pub fn octal_test() {
  assert int_extra.to_octal(11) == 13
  assert int_extra.to_octal(16) == 20
  assert int_extra.to_octal(8) == 10
  assert int_extra.to_octal(5) == 5
}
