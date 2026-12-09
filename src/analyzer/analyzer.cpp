//! Implementation of the analyzer.

#include "./analyzer.hpp"

#include "parser/parser.hpp"
#include <string>
#include <variant>

using namespace analyzer;

/// Return a map with the absolute positions of the labels.
std::map<std::string, size_t> analyzer::analyze_labels(const std::vector<parser::sentence>& vec) {
  std::map<std::string, size_t> labels;
  size_t index = 0;
  for (const auto& sen : vec) {
    if (std::holds_alternative<std::string>(sen)) {
      labels.insert({std::get<std::string>(sen), index});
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
