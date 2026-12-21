// Types of the analyzer.

package analyzer

number :: distinct int
label :: distinct string
register :: distinct u8

// Possible arguments types.
ArgTypes :: union #no_nil {
  number,
  label,
  register,
}

// A analyzed generic instruction.
Instruction :: struct {
  name: string,
  args: []ArgTypes,
}

// The output of the analuyzer.
AnaylizerOutput :: struct {
  labels: map[string]uint,
  instructions: []ArgTypes,
}

// Possible errors returned by the analyzer.
AnalyzerError :: enum {
  BadNumber,
}
