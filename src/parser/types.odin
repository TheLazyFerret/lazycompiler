// The types of the parser.

package parser

SEPARATOR :: u8(':')
COMMA :: u8(',')

// The state of the parser.
Parser :: struct {
  data: []u8,
  pos: uint,
}

// A single parsed instruction.
ParsedInstruction :: struct {
  name: string,
  arguments: []string,
}

ParseInstructionError :: struct {
  msg: string,
  pos: uint,
}

// Error returned during the parsing.
ParserError :: union {
  ParseInstructionError,
}
