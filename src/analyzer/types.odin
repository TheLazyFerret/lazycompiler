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

// A analyzed generic instruction.
Instruction :: struct {
  name: string,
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
  UnkownArgumentType,
  RepeatedLabel,
}
