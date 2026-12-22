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

// Returns true if the character is a valid instruction name char.
is_instruction_name_char :: proc(char: u8) -> bool {
  if unicode.is_upper(rune(char)) {
    return true
  } else if unicode.is_digit(rune(char)) {
    return true
  }
  return false
}

// Return true if the character is a valid label char.
is_label_char :: proc(char: u8) -> bool {
  if unicode.is_letter(rune(char)) {
    return true
  } else if unicode.is_digit(rune(char)) {
    return true
  } else if char == '_' || char == '-' {
    return true
  }
  return false
}

// Returns true if the character is a instruction delimitier.
is_instruction_delimiter :: proc(char: u8) -> bool {
  if unicode.is_white_space(rune(char)) {
    return true
  } else if char == ';' || char == ',' {
    return true
  }
  return false
}

// Returns a slice with the extract name from the data, advancing in the parser.
parse_instruction_name :: proc(parser: ^Parser) -> []u8 {
  // This should be checked by the parse_instruction proc.
  assert(is_instruction_name_char(parser.data[parser.pos]))
  original_pos := parser.pos
  for parser.pos < len(parser.data) {
    if !is_instruction_name_char(parser.data[parser.pos]) do break
    parser.pos += 1
  }
  return parser.data[original_pos:parser.pos]
}

// Return a slice with the not analyzed instruction argument.
parse_argument :: proc(parser: ^Parser) -> []u8 {
  original_pos := parser.pos
  for parser.pos < len(parser.data) {
    char := parser.data[parser.pos]
    if is_instruction_delimiter(char) {
      break
    }
    parser.pos += 1
  }
  return parser.data[original_pos:parser.pos]
}

// Parse a comment.
parse_comment :: proc(parser: ^Parser) -> []u8 {
  assert(parser.data[parser.pos] == COMMENT_BEGIN)
  original_pos := parser.pos
  for parser.pos < len(parser.data) {
    if parser.data[parser.pos] == ENDLINE {
      break
    }
    parser.pos += 1
  }
  return parser.data[original_pos:parser.pos]
}

// Parse a single instruction, returning it if not find any error.
parse_instruction :: proc(parser: ^Parser, allocator:= context.allocator) -> (ParsedInstruction, ParserError) {
  if !is_instruction_name_char(parser.data[parser.pos]) {
    return {}, .BadInstName
  }
  // Parse the name of the instruction.
  name := transmute(string)parse_instruction_name(parser)
  skip_whitespaces(parser)
  if parser.pos >= len(parser.data) {
    // The file ended too soon.
    return ParsedInstruction{}, .UnexpectedSymbol
  } else if parser.data[parser.pos] == SENTENCE_SEPARATOR {
    // No arguments sentence.
    parser.pos += 1
    return ParsedInstruction{name, {}}, {}
  } else if parser.data[parser.pos] != INSTR_SEPARATOR {
    // There should be arguments, but found an unexpected symbol.
    return {}, .UnexpectedSymbol
  }
  parser.pos += 1
  args := make([dynamic]string, allocator) // Array for holding the arguments.
  for parser.pos < len(parser.data) {
    // Parse the argument.
    skip_whitespaces(parser)
    arg := parse_argument(parser)
    if len(arg) == 0 {
      delete(args)
      return {}, .ExpectedMoreArgs
    }
    skip_whitespaces(parser)
    if (parser.pos >= len(parser.data)) {
      delete(args)
      return {}, .ExpectedMoreArgs
    }
    append(&args, transmute(string)arg)
    if parser.data[parser.pos] == ARG_SEPARATOR {
      parser.pos += 1
      continue
    } else if parser.data[parser.pos] == SENTENCE_SEPARATOR {
      break
    } else {
      delete(args)
      return {}, .UnexpectedSymbol
    }
  }
  parser.pos += 1
  return ParsedInstruction{name, args[:]}, .None
}

// Parse a single label.
parse_label :: proc(parser: ^Parser) -> (ParsedLabel, ParserError) {
  assert(parser.data[parser.pos] == LABEL_BEGIN)
  original_pos := parser.pos
  parser.pos += 1
  for parser.pos < len(parser.data) {
    if !is_label_char(parser.data[parser.pos]) {
      break
    }
    parser.pos += 1
  }
  label := parser.data[original_pos + 1:parser.pos]
  skip_whitespaces(parser)

  if parser.pos >= len(parser.data) {
    // The file expected too soon.
    return {}, .UnexpectedSymbol
  } else if parser.data[parser.pos] != SENTENCE_SEPARATOR {
    return {}, .UnexpectedSymbol
  }
  parser.pos += 1
  return transmute(ParsedLabel)label, .None
}

// Parse the data.
parse :: proc(data: []u8, allocator := context.allocator) -> ([]ParsedSentence, ParserError) {
  p := Parser{data, 0}

  result := make([dynamic]ParsedSentence, allocator)

  for p.pos < len(p.data) {
    skip_whitespaces(&p)
    if (p.pos >= len(p.data)) {
      break
    }
    char := p.data[p.pos]
    if is_instruction_name_char(char) {
      // Instruction parsing.
      ok, err := parse_instruction(&p, allocator)
      if err != nil {
        delete(result)
        return {}, err
      }
      append(&result, ok)
    } else if char == '@' {
      // Label parsing.
      ok, err := parse_label(&p)
      if err != nil {
        delete(result)
        return {}, err
      }
      append(&result, ok)
    } else if char == '#' {
      // Comment parsing.
      _ = parse_comment(&p)
    } else {
      delete(result)
      return {}, .UnexpectedSymbol
    }

  }

  return result[:], {}
}

// Clean all allocated memory in the sentences slice.
delete_parser_result :: proc(sentences: []ParsedSentence) {
  for sentence in sentences {
    if inst, ok := sentence.(ParsedInstruction); ok do delete(inst.arguments)
  }
  delete(sentences)
}
