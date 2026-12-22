// Takes the output of the parser and return a ready to compile.

package analyzer

import "core:strconv"
import "core:unicode"

import "../parser"

// Analyze the name of the instruction, and return the correspondient enum variant.
analyze_instruction_name :: proc(name: string) -> Instruction_Type {
  switch name {
  case "NOP":
    return .NOP
  case "LI":
    return .LI
  case "JMP":
    return .JMP
  case "JZ":
    return .JZ
  case "JNZ":
    return .JNZ
  case "MOV":
    return .MOV
  case "ADD":
    return .ADD
  case "SUB":
    return .SUB
  case "AND":
    return .AND
  case "OR":
    return .OR
  }
  return .UNKNOWN
}

// Attempt to convert the argument into a number.
analyze_number :: proc(arg: string) -> (number, Analyzer_Error) {
  n := 0
  result, ok := strconv.parse_int(arg, n = &n)
  if !ok || n != len(arg) {
    return {}, Bad_Number{arg}
  } else if result > max(number) {
    return {}, Number_Too_Big{result, max(number)}
  }
  return number(result), {}
}

// Attempt to convert the argument into a register.
analyze_register :: proc(arg: string) -> (register, Analyzer_Error) {
  n := 0
  result, ok := strconv.parse_uint(arg[1:], n = &n)
  if !ok || n != len(arg[1:]) {
    return {}, Bad_Register{arg}
  } else if result > uint(max(register)) {
    return {}, Number_Too_Big{int(result), int(max(register))}
  }
  return register(result), {}
}

// Return an analyzer instruction, parsing each argument.
analyze_instruction :: proc(p: parser.Parsed_Instruction, allocator := context.allocator) -> (ok: Instruction, err: Analyzer_Error) {
  instr: Instruction

  // Analyze the name, attempting to convert it into a enum variant.
  instr.type = analyze_instruction_name(p.name)
  if instr.type == .UNKNOWN {
    return {}, Unknown_Instruction{p.name}
  }

  analyzed_args := make([dynamic]Arg_Types, allocator)

  // Analyze the arguments.
  for p_arg in p.arguments {
    first_char := p_arg[0]
    if first_char == '@' {
      // Is a label reference.
      append(&analyzed_args, label(p_arg[1:]))
    } else if unicode.is_digit(rune(first_char)) || first_char == '-' {
      // Is a number.
      n := analyze_number(p_arg) or_return
      append(&analyzed_args, n)
    } else if first_char == '$' {
      // Is a register.
      n := analyze_register(p_arg) or_return
      append(&analyzed_args, n)
    } else {
      delete(analyzed_args)
      return {}, Unknown_Argument_Type{p_arg}
    }
  }

  instr.args = analyzed_args[:]
  return instr, {}
}

// Analyze the output of the parser, converting it into a internal representation.
analyze :: proc(data: []parser.Parsed_Sentence, allocator := context.allocator) -> (ok: Analyzer_Output, err: Analyzer_Error) {
  labels := make(map[label]uint, allocator)
  instructions := make([dynamic]Instruction, allocator)
  for p_setence, n in data {
    switch v in p_setence {
    case parser.Parsed_Instruction:
      instr, err := analyze_instruction(v, allocator)
      if err != nil {
        delete(labels)
        delete_instructions(instructions[:])
        return {}, err
      }
      append(&instructions, instr)
    case parser.Parsed_Label:
      if _, ok := labels[v]; ok {
        delete(labels)
        delete_instructions(instructions[:])
        return {}, Repeated_Label{v}
      }
      map_insert(&labels, v, uint(n))
    }
  }
  ok.instructions = instructions[:]
  ok.labels = labels
  return
}

// Clean all the memory allocated for the slices in the AnalyzerOutput.
delete_analyzer_output :: proc(out: Analyzer_Output) {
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
