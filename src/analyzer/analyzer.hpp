//! Next step of the compilation, reading the result of the parser.

#pragma once

#include <expected>
#include <map>
#include <memory>
#include <string>

#include "constants/constants.hpp"
#include "instruction/instruction.hpp"
#include "parser/parser.hpp"

namespace analyzer {

using labels_t = std::map<std::string, constants::label_t>;

std::expected<std::vector<instruction::instruction_t>, std::string> analyze(const std::vector<parser::sentence>&);

labels_t analyze_labels(const std::vector<parser::sentence>&);
std::vector<parser::Inst> remove_labels(const std::vector<parser::sentence>&);

std::expected<std::vector<instruction::argument_t>, std::string> analyze_arguments(
    const std::vector<parser::parser_arg_t>&, const labels_t&);

}; // namespace analyzer
