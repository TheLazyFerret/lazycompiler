// The types of the parser.

package parser

// The state of the parser.
Parser :: struct {
  data: []u8,
  pos: uint,
}

// A single parsed instruction.
Parsed_Instruction :: struct {
  name: string,
  arguments: []string,
}

// A single parsed label.
Parsed_Label :: string

// A union with the possible parser sentences.
// Comments are dropped during parsing.
Parsed_Sentence :: union {
  Parsed_Instruction,
  Parsed_Label,
}

// Errors returned by the parser.
Parser_Error :: union {
  Expected_More_Args,
  Unexpected_Symbol,
}

Expected_More_Args :: distinct bool

Unexpected_Symbol :: struct {
  pos: uint,
}
