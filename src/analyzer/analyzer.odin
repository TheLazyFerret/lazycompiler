// Takes the output of the parser and return a ready to compile.

package analyzer

import "core:strconv"

// Attempt to convert the argument into a number.
parse_number :: proc(arg: string) -> (number, AnalyzerError) {
  n := 0
  result, ok := strconv.parse_int(arg, n = &n)
  if !ok || n != len(arg) {
    return {}, .BadNumber
  }
  return number(result), {}
}

// Attempt to convert the argument into a register.
parse_register :: proc(arg: string) -> (register, AnalyzerError) {
  n := 0
  result, ok := strconv.parse_uint(arg, n = &n)
  if !ok || n != len(arg) {
    return {}, .BadNumber
  }
  return register(result), {}
}
