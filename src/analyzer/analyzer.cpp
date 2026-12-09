//! Implementation of the analyzer.

#include "./analyzer.hpp"

#include <expected>
#include <format>
#include <string>
#include <variant>
#include <vector>

#include "constants/constants.hpp"
#include "instruction/instruction.hpp"
#include "parser/parser.hpp"

using namespace analyzer;
using namespace constants;

/// Return a map with the absolute positions of the labels.
labels_t analyzer::analyze_labels(const std::vector<parser::sentence>& vec) {
  labels_t labels;
  size_t index = 0;
  for (const auto& sen : vec) {
    if (std::holds_alternative<std::string>(sen)) {
      labels.insert({std::get<std::string>(sen), static_cast<label_t>(index)});
    }
    ++index;
  }
  return labels;
}

/// Remove from a vector of sentences the labels, letting only the parsed instructions.
std::vector<parser::Inst> analyzer::remove_labels(const std::vector<parser::sentence>& vec) {
  std::vector<parser::Inst> parsed_instructions;
  for (const auto& sen : vec) {
    if (std::holds_alternative<parser::Inst>(sen)) {
      parsed_instructions.push_back(std::get<parser::Inst>(sen));
    }
  }
  return parsed_instructions;
}

using instruction_t = instruction::instruction_t;

/// Analyze all the parsed sentences, and return a vector with the Instructions.
std::expected<std::vector<instruction_t>, std::string> analyzer::analyze(const std::vector<parser::sentence>& v) {
  const auto label_map = analyze_labels(v);
  const auto parsed_instructions = remove_labels(v);

  std::vector<instruction_t> analyzed_instructions;

  for (const auto& ins : parsed_instructions) {
    const auto instruction_name = instruction::string_to_instruction(ins.inst_name);
    if (!instruction_name.has_value()) {
      return std::unexpected(std::format("Unexpected instructions: {}", ins.inst_name));
    }
    const auto arguments_result = analyze_arguments(ins.params, label_map);
    if (!arguments_result) {
      return std::unexpected(arguments_result.error());
    }
    auto instruction_result = instruction::factory(instruction_name.value(), arguments_result.value());
    if (!instruction_result) {
      return std::unexpected(instruction_result.error());
    }
    analyzed_instructions.push_back(std::move(instruction_result.value()));
  }
  return analyzed_instructions;
}

using parg_t = parser::parser_arg_t;
using argument_t = instruction::argument_t;

using v_argument_t = std::vector<argument_t>;

/// Analyze the vector of parsed parameters and return a vector with the labels resolved.
std::expected<v_argument_t, std::string> analyzer::analyze_arguments(const std::vector<parg_t>& v, const labels_t& m) {
  v_argument_t arguments;
  for (const auto& arg : v) {
    if (std::holds_alternative<std::string>(arg)) {
      // Label resolution.
      const auto label_find = m.find(std::get<std::string>(arg));
      if (label_find == m.end()) {
        return std::unexpected(std::format("Label not found: {}", std::get<std::string>(arg)));
      }
      arguments.push_back(label_find->second);
    } else if (std::holds_alternative<reg_t>(arg)) {
      // Register resolution.
      const auto reg = std::get<reg_t>(arg);
      if (reg >= NUMBER_OF_REGISTER) {
        return std::unexpected(std::format("Unkown register: {}", reg));
      }
      arguments.push_back(reg);
    } else {
      // Number (Just push it).
      arguments.push_back(std::get<number_t>(arg));
    }
  }
  return arguments;
}
