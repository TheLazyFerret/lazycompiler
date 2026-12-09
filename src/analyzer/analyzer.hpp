//! Next step of the compilation, reading the result of the parser.

#pragma once

#include <map>
#include <memory>
#include <string>

#include "instruction/instruction.hpp"
#include "parser/parser.hpp"

namespace analyzer {

using Instruction_t = std::unique_ptr<instruction::Instruction>;

std::vector<Instruction_t> analyze(const std::vector<parser::sentence>&);

std::map<std::string, size_t> analyze_labels(const std::vector<parser::sentence>&);
std::vector<parser::Inst> remove_labels(const std::vector<parser::sentence>&);

}; // namespace analyzer
