package main

import "core:testing"

day01 :: proc(input: string = "") -> int {
  // Add the Day 01 solution here.
  return 0
}

when ODIN_TEST {
  @(test)
  day01_part1_examples :: proc(t: ^testing.T) {
    test_examples(t, "day01.json", "a", day01)
  }
}
