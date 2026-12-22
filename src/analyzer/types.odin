// Types of the analyzer.

package analyzer

number :: int
label :: string
register :: u8

// Possible arguments types.
ArgTypes :: union #no_nil {
  number,
  label,
  register,
}

InstructionType :: enum {
  UNKNOWN, // Not registered instruction.
  // Basic instructions.
  NOP,
  // Load instructions.
  LI,
  // Jump instructions.
  JMP,
  JZ,
  JNZ,
  // Alu instructions.
  MOV,
  ADD,
  SUB,
  AND,
  OR,
}

// A analyzed generic instruction.
Instruction :: struct {
  type: InstructionType,
  args: []ArgTypes,
}

// The output of the analuyzer.
AnalyzerOutput :: struct {
  instructions: []Instruction,
  labels: map[label]uint,
}

// Possible errors returned by the analyzer.
AnalyzerError :: enum {
  None,
  BadNumber,
  NumberTooBig,
  UnknownArgumentType,
  RepeatedLabel,
  UnknownInstruction,
}
