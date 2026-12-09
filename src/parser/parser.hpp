//! Parser of the compiler.
//! The language is super simple, basically being as a big regular language.

#pragma once

#include <expected>
#include <iostream>
#include <string>
#include <string_view>
#include <variant>
#include <vector>

#include "constants/constants.hpp"

namespace parser {

using parser_arg_t = std::variant<constants::number_t, constants::reg_t, std::string>;

// Parsed Instruction.
struct Inst {
  Inst() noexcept = default;                                         // Default constructor.
  explicit Inst(std::string_view name) noexcept : inst_name(name) {} // Constructor with inst.
  Inst(const Inst&) = default;                                       // Copy constructor.
  Inst& operator=(const Inst&) = default;                            // Copy assignment.
  Inst(Inst&&) = default;                                            // Move constructor.
  Inst& operator=(Inst&&) = default;                                 // Move assigment.

  std::string inst_name;     // Name of the instruction.
  std::vector<parser_arg_t> params; // parameters of the instruction.
};

using sentence = std::variant<Inst, std::string>;

std::expected<std::vector<sentence>, std::string> parse_stream(std::istream&);

namespace impl {

std::expected<constants::number_t, std::string> parse_number(std::istream&);
std::expected<std::string, std::string> parse_label(std::istream&);
std::expected<unsigned char, std::string> parse_register(std::istream&);
std::expected<std::string, std::string> parse_name(std::istream&);
std::expected<std::string, std::string> parse_comment(std::istream&);

std::expected<Inst, std::string> parse_instruction(std::istream&);

void skip_whitespaces(std::istream&);

bool is_digit(char) noexcept;
bool is_whitespace(char) noexcept;
bool is_label_character(char) noexcept;
inline bool is_caps(char c) noexcept { return (c >= 65) && (c <= 90); }

}; // namespace impl

} // namespace parser
