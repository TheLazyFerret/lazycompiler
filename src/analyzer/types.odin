// Types of the analyzer.

package analyzer

number :: int
label :: string
register :: u8

// Possible arguments types.
Arg_Types :: union #no_nil {
  number,
  label,
  register,
}

Instruction_Type :: enum {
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
  type: Instruction_Type,
  args: []Arg_Types,
}

// The output of the analuyzer.
Analyzer_Output :: struct {
  instructions: []Instruction,
  labels: map[label]uint,
}

// Possible errors returned by the analyzer.
Analyzer_Error :: union {
  Bad_Number,
  Bad_Register,
  Number_Too_Big,
  Unknown_Argument_Type,
  Repeated_Label,
  Unknown_Instruction,
}

Bad_Number :: struct {
  str: string,
}

Bad_Register :: struct {
  str: string,
}

Number_Too_Big :: struct {
  number: int,
  max: int,
}

Unknown_Argument_Type :: struct {
  str: string,
}

Repeated_Label :: struct {
  label: string,
}

Unknown_Instruction :: struct {
  str: string,
}
