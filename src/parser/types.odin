// The types of the parser.

package parser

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

ParseInstructionError :: distinct string

// Error returned during the parsing.
ParserError :: union {
  ParseInstructionError,
}
