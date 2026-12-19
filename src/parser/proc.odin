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
is_instruction_name_symbol :: proc(symbol: rune) -> bool {
  if unicode.is_upper(symbol) {
    return true
  } else if unicode.is_digit(symbol) {
    return true
  }
  return false
}

// Advance positions until find a whitespace.
parse_instruction_name :: proc(parser: ^Parser, allocator: runtime.Allocator) -> (uint, ParserError) {
  return 0, ParseInstructionError{}
}

// Parse a single instruction, returning the instruction, and the end position of it.
parse_instruction :: proc(parser: ^Parser, allocator: runtime.Allocator) -> (ParsedInstruction, ParserError) {
  return {}, ParseInstructionError{}
}
