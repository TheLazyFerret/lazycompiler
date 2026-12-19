//! Test for the parser package.

package tests

import "../src/parser"
import "core:testing"

@(test)
parse_instruction_name_test :: proc(t: ^testing.T) {
  str :: string("INSTR1   ")
  slice := transmute([]u8)str

  p := parser.Parser{slice, 0}
  result := parser.parse_instruction_name(&p)
  testing.expect(t, transmute(string)result == "INSTR1")
  testing.expect(t, p.pos == 6)
}
