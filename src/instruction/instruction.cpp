//! Implementation of the functions used by the instructions.

#include "./instruction.hpp"

#include <string>

using namespace instruction;

/// Convert the InstructionName enum class to a std::string.
std::string instruction::instruction_to_string(InstructionName i) noexcept {
  switch (i) {
  case InstructionName::NOP:
    return "NOP";
  default:
    return "Unkwown instruction";
  }
}

/// Convert NOP into a string.
std::string NOP::to_string() const { return instruction_to_string(inst_name); }
