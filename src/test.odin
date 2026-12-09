#+test
package main

import "core:encoding/json"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

EXAMPLE_DIRECTORY :: "examples/2026"

Example :: struct {
  input: string,
  answers: map[string]string,
}

load_examples :: proc(t: ^testing.T, filename: string) -> []Example {
  path := fmt.tprintf("%s/%s", EXAMPLE_DIRECTORY, filename)
  data, read_err := os.read_entire_file(path, context.temp_allocator)
  if !testing.expectf(t, read_err == nil, "Could not read %s (%v). Fetch this day's examples first.", path, read_err) {
    return nil
  }

  examples: []Example
  parse_err := json.unmarshal(data, &examples, allocator = context.temp_allocator)
  if !testing.expectf(t, parse_err == nil, "Could not parse %s (%v)", path, parse_err) {
    return nil
  }

  testing.expectf(t, len(examples) > 0, "No examples in %s", path)
  return examples
}

test_examples :: proc(t: ^testing.T, filename, part: string, solve: proc(string) -> $Result) {
  examples := load_examples(t, filename)
  if len(examples) == 0 {
    return
  }

  checked := false
  for example, index in examples {
    expected, has_answer := example.answers[part]
    if !has_answer {
      continue
    }

    actual := fmt.tprintf("%v", solve(example.input))
    testing.expectf(t, actual == expected, "%s part %s example %d: expected %q, got %q",
      filename, part, index + 1, expected, actual)
    checked = true
  }
  testing.expectf(t, checked, "%s has no expected answer for part %s", filename, part)
}

@(test)
fixtures_load :: proc(t: ^testing.T) {
  files, read_err := os.read_all_directory_by_path(EXAMPLE_DIRECTORY, context.temp_allocator)
  if !testing.expectf(t, read_err == nil, "Could not read %s (%v). Fetch examples first.", EXAMPLE_DIRECTORY, read_err) {
    return
  }

  fixture_count := 0
  for file in files {
    if !strings.has_prefix(file.name, "day") || !strings.has_suffix(file.name, ".json") {
      continue
    }
    fixture_count += 1
    for example, index in load_examples(t, file.name) {
      testing.expectf(t, len(example.input) > 0, "%s example %d has no input", file.name, index + 1)
    }
  }
  testing.expectf(t, fixture_count > 0, "No day fixtures found in %s", EXAMPLE_DIRECTORY)
}
