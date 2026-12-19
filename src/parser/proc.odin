// LL-kind parser of the language.

package parser

import "base:runtime"
import "core:unicode"

// Advance positions in the parser until find a not whitespace character.
skip_whitespaces :: proc(parser: ^Parser) {
  assert(parser != nil)
  for parser.pos < len(parser.data) {
    current := parser.data[parser.pos]
    if !unicode.is_white_space(rune(current)) {
      break
    }
    parser.pos += 1
  }
}

// Returns true if the rune is a valid string symbol.
is_instruction_name_symbol :: proc(char: u8) -> bool {
	if unicode.is_upper(rune(char)) {
    return true
  } else if unicode.is_digit(rune(char)) {
    return true
  }
  return false
}

// Returns a slice with the extract name from the data, advancing in the parser.
parse_instruction_name :: proc(parser: ^Parser) -> []u8 {
	// This should be checked by the parse_instruction proc.
	assert(is_instruction_name_symbol(parser.data[parser.pos]))
	original_pos := parser.pos
	for parser.pos < len(parser.data) {
		if !is_instruction_name_symbol(parser.data[parser.pos]) do break
		parser.pos += 1
	}
  return parser.data[original_pos:parser.pos]
}

// Parse a single instruction, returning the instruction, and the end position of it.
parse_instruction :: proc(parser: ^Parser, allocator: runtime.Allocator) -> (ParsedInstruction, ParserError) {
  return {}, ParseInstructionError{}
}
