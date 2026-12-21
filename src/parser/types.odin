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

// A single parsed label.
ParsedLabel :: distinct string

// A union with the possible parser sentences.
// Comments are dropped during parsing.
ParsedSentence :: union {
  ParsedInstruction,
  ParsedLabel,
}

// Enum of errors returned by the parser.
ParserError :: enum {
  BadInstName,
  ExpectedMoreArgs,
  UnexpectedSymbol,
}
