//! Inner representation of the instruction of the language.

#pragma once

#include <array>
#include <expected>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <variant>
#include <vector>

#include "constants/constants.hpp"

namespace instruction {

class Instruction; // Fordward declaration.
using instruction_t = std::unique_ptr<Instruction>;

using argument_t = std::variant<constants::reg_t, constants::number_t, constants::label_t>;

/// Enum representing each instruction.
enum class InstructionName : size_t { NOP, ADD };

constexpr auto INSTRUCTION_NAME_STRING = std::to_array<std::string_view>({"NOP", "ADD"});

std::string instruction_to_string(InstructionName);
std::optional<InstructionName> string_to_instruction(const std::string&) noexcept;

/// Base class that represents each instruction.
class Instruction {
public:
  virtual ~Instruction() {} // Virtual destructor.

  /// Return the type of instruction is in InstructionName. Shouldn't need to be overriden.
  inline virtual InstructionName name() const noexcept { return inst_name; }
  /// Method that compiles the Instruction to our machine code.
  virtual std::string compile() const = 0;
  /// Transform the Instruction into a string representation.i
  virtual std::string to_string() const = 0;

protected:
  explicit Instruction(InstructionName n) noexcept : inst_name(n) {} // Protected constructor.
  InstructionName inst_name;
};

class NOP : public Instruction {
public:
  // Special methods.
  NOP() : Instruction(InstructionName::NOP) {} // Default constructor.
  ~NOP() override = default;                   // Destructor.

  std::string to_string() const final;
};

std::expected<instruction_t, std::string> factory(InstructionName, const std::vector<argument_t>&);

} // namespace instruction
