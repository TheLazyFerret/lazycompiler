// The types of the parser.

package tokenizer

INSTR_SEPARATOR :: u8(':')
SENTENCE_SEPARATOR :: u8(';')
ARG_SEPARATOR :: u8(',')
LABEL_BEGIN :: u8('@')
COMMENT_BEGIN :: u8('#')
ENDLINE :: u8('\n')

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

ParseInstructionError :: struct {
  msg: string,
  pos: uint,
}

ParseLabelError :: struct {
  msg: string,
  pos: uint,
}

// Error returned during the parsing.
ParserError :: union {
  ParseInstructionError,
  ParseLabelError,
}
