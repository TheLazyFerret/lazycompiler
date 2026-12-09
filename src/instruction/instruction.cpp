//! Implementation of the functions used by the instructions.

#include "./instruction.hpp"

#include <optional>
#include <string>

using namespace instruction;

/// Convert the InstructionName enum class to a std::string.
std::string instruction::instruction_to_string(InstructionName i) {
  if (static_cast<size_t>(i) >= INSTRUCTION_NAME_STRING.size()) {
    return "Unkwon instruction";
  }
  return std::string(INSTRUCTION_NAME_STRING[static_cast<size_t>(i)]);
}

/// Convert a string into a instruction name if there is some,
/// and return None if it is not possible the conversion.
std::optional<InstructionName> instruction::string_to_instruction(const std::string& str) noexcept {
  for (size_t i = 0; i < INSTRUCTION_NAME_STRING.size(); ++i) {
    if (INSTRUCTION_NAME_STRING[i] == str) {
      return static_cast<InstructionName>(i);
    }
  }
  return std::nullopt;
}

/// Convert NOP into a string.
std::string NOP::to_string() const { return instruction_to_string(inst_name); }
