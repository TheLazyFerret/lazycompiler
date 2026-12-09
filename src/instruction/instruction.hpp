//! Inner representation of the instruction of the language.

#pragma once

#include <string>

namespace instructions {

/// Enum representing each instruction.
enum class InstructionName { NOP };

std::string instruction_to_string(InstructionName);

struct Instruction {};

} // namespace instructions
