// Takes the output of the parser and return a ready to compile.

package analyzer

import "core:strconv"
import "core:unicode"

import "../parser"

// Attempt to convert the argument into a number.
parse_number :: proc(arg: string) -> (number, AnalyzerError) {
  n := 0
  result, ok := strconv.parse_int(arg, n = &n)
  if !ok || n != len(arg) {
    return {}, .BadNumber
  } else if result > int(max(number)) {
    return {}, .NumberTooBig
  }
  return number(result), .None
}

// Attempt to convert the argument into a register.
parse_register :: proc(arg: string) -> (register, AnalyzerError) {
  n := 0
  result, ok := strconv.parse_uint(arg[1:], n = &n)
  if !ok || n != len(arg[1:]) {
    return {}, .BadNumber
  } else if result > uint(max(register)) {
    return {}, .NumberTooBig
  }
  return register(result), .None
}

// Return an analyzer instruction, parsing each argument.
analyze_instruction :: proc(p: parser.ParsedInstruction, allocator := context.allocator) -> (ok: Instruction, err: AnalyzerError) {
  instr: Instruction
  instr.name = p.name
  analyzed_args := make([dynamic]ArgTypes, allocator)

  for p_arg in p.arguments {
    first_char := p_arg[0]
    if first_char == '@' {
      // Is a label reference.
      append(&analyzed_args, label(p_arg[1:]))
    } else if unicode.is_digit(rune(first_char)) || first_char == '-' {
      // Is a number.
      n := parse_number(p_arg) or_return
      append(&analyzed_args, n)
    } else if first_char == '$' {
      // Is a register.
      n := parse_register(p_arg) or_return
      append(&analyzed_args, n)
    } else {
      delete(analyzed_args)
      return {}, .UnkownArgumentType
    }
  }

  instr.args = analyzed_args[:]
  return instr, .None
}

// Analyze the output of the parser, converting it into a internal representation.
analyze :: proc(data: []parser.ParsedSentence, allocator := context.allocator) -> (ok: AnalyzerOutput, err: AnalyzerError) {
  labels := make(map[label]uint, allocator)
  instructions := make([dynamic]Instruction, allocator)
  for p_setence, n in data {
    switch v in p_setence {
    case parser.ParsedInstruction:
      instr, err := analyze_instruction(v, allocator)
      if err != nil {
        delete(labels)
        delete_instructions(instructions[:])
        return {}, err
      }
      append(&instructions, instr)
    case parser.ParsedLabel:
    	if _, ok := labels[v]; ok {
     		delete(labels)
       	delete_instructions(instructions[:])
        return {}, .RepeatedLabel
     }
      map_insert(&labels, v, uint(n))
    }
  }
  ok.instructions = instructions[:]
  ok.labels = labels
  return
}

// Clean all the memory allocated for the slices in the AnalyzerOutput.
delete_analyzer_output :: proc(out: AnalyzerOutput) {
	delete_instructions(out.instructions)
	delete(out.labels)
}

// Clean all the memory allocated by the instructions.
delete_instructions :: proc(instrs: []Instruction) {
	for instr in instrs {
		delete(instr.args)
	}
	delete(instrs)
}
