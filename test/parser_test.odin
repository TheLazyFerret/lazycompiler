//! Test for the parser package.

package parser_test

import "../src/parser"
import "core:testing"

INSTRUCTION_DATA :: string("INSTR1 : dun,     ejw    , 3843, $hdhe,gheruw;")
INSTRUCTION_DATA_BAD :: string("INSTR1 : dun, ;")
LABEL_DATA :: string("@label12832_28XHS       ;")
LABEL_DATA_BAD :: string("@label")

@(test)
parse_instruction_name_test :: proc(t: ^testing.T) {
  str :: string("INSTR1   ")
  slice := transmute([]u8)str

  p := parser.Parser{slice, 0}
  result := parser.parse_instruction_name(&p)
  testing.expect(t, transmute(string)result == "INSTR1")
  testing.expect(t, p.pos == 6)
}

@(test)
parse_instruction_test_1 :: proc(t: ^testing.T) {
  data := transmute([]u8)INSTRUCTION_DATA
  p := parser.Parser{data, 0}
  ok, err := parser.parse_instruction(&p)

  testing.expect(t, err == nil)
  testing.expect(t, ok.name == "INSTR1")
  testing.expect(t, len(ok.arguments) == 5)
  delete(ok.arguments)
}

@(test)
parse_instruction_test_2 :: proc(t: ^testing.T) {
  data := transmute([]u8)INSTRUCTION_DATA_BAD
  p := parser.Parser{data, 0}
  _, err := parser.parse_instruction(&p)

  testing.expect(t, err != nil)
}

@(test)
parse_label_test_1 :: proc(t: ^testing.T) {
	data := transmute([]u8)LABEL_DATA
	p := parser.Parser{data, 0}
	ok, err := parser.parse_label(&p)

	testing.expect(t, err == nil)
	testing.expect(t, transmute(string)ok == "label12832_28XHS")
}
