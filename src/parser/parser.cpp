//! Unit implementation template.

#include "./parser.hpp"

#include <cassert>
#include <charconv>
#include <expected>
#include <format>
#include <system_error>

#include "constants/constants.hpp"

using namespace parser;
using namespace parser::impl;
using namespace constants;

/// Return true if the character is a valid ASCII digit character.
bool parser::impl::is_digit(char c) noexcept {
  if (c >= 48 && c <= 57) {
    return true;
  }
  return false;
}

/// Return true if the character is a whitespace character.
bool parser::impl::is_whitespace(char c) noexcept {
  if (c == ' ' || c == '\n' || c == '\t' || c == '\r') {
    return true;
  }
  return false;
}

/// Return true if the character is a valid label one.
bool parser::impl::is_label_character(char c) noexcept {
  if (c >= 65 && c <= 90) {
    return true; // A-Z
  } else if (c >= 97 && c <= 122) {
    return true; // a-z
  } else if (c >= 48 && c <= 57) {
    return true; // 0-9
  } else if (c == '_') {
    return true;
  }
  return false;
}

/// Advance in the stream until find a not whitespace character.
void parser::impl::skip_whitespaces(std::istream& stream) {
  while (stream.good() && is_whitespace(stream.peek())) {
    stream.get();
  }
}

/// Parse a normal number.
std::expected<number_t, std::string> parser::impl::parse_number(std::istream& stream) {
  std::string buffer;
  if (stream.peek() == '-') {
    buffer.push_back(stream.get());
  } else if (stream.peek() == '0') {
    stream.get(); // Remove the character from the stream.
    return 0;
  }
  while (stream.good()) {
    if (!is_digit(stream.peek())) {
      break;
    }
    buffer.push_back(stream.get());
  }
  number_t value = 0;
  const auto [_, ec] = std::from_chars(buffer.data(), buffer.data() + buffer.size(), value);
  if (ec != std::errc()) {
    return std::unexpected(
        std::format("Error parsing a number, unable to convert to number ({})", std::make_error_code(ec).message()));
  }
  return value;
}

/// Parse a label. Start with '@', and it is followed by letters, numbers.
std::expected<std::string, std::string> parser::impl::parse_label(std::istream& stream) {
  if (stream.get() != '@') {
    return std::unexpected("Error parsing label, Expected a '@'.");
  }
  std::string buffer;
  while (stream.good()) {
    if (!is_label_character(stream.peek())) {
      break;
    }
    buffer.push_back(stream.get());
  }
  if (buffer.empty()) {
    return std::unexpected("Error parsing label, the label is empty.");
  }
  return buffer;
}

// Parse a register. Start with a $, and it is followed by a serie of numbers.
std::expected<reg_t, std::string> parser::impl::parse_register(std::istream& stream) {
  if (stream.get() != '$') {
    return std::unexpected("Error parsing register, expected a '$'");
  }
  const auto parse_number_result = parse_number(stream);
  if (!parse_number_result) {
    return std::unexpected(std::format("Error parsing register: {}", parse_number_result.error()));
  } else if (parse_number_result.value() < 0) {
    return std::unexpected("Error parsing register, the number is negative.");
  }
  return static_cast<unsigned char>(parse_number_result.value());
}

/// Parse a single instruction name, being a full caps and numbers string, starting with a character.
std::expected<std::string, std::string> parser::impl::parse_name(std::istream& stream) {
  if (!is_caps(stream.peek())) {
    return std::unexpected("Error parsing instruction name, it doesn't start with caps.");
  }
  std::string buffer;
  while (stream.good()) {
    if (!is_caps(stream.peek()) && !is_digit(stream.peek())) {
      break;
    }
    buffer.push_back(stream.get());
  }
  return buffer;
}

/// Parse a comment, starting with '#' and end at the end of the line.
std::expected<std::string, std::string> parser::impl::parse_comment(std::istream& stream) {
  if (stream.peek() != '#') {
    return std::unexpected("Error parsing comment, expected a '#'.");
  }
  stream.get();
  std::string buffer;
  while (stream.good()) {
    if (stream.peek() == '\n') {
      break;
    }
    buffer.push_back(stream.get());
  }
  if ((stream.peek() != '\n') && !stream.eof()) {
    return std::unexpected("Error parsing comment, expected '\\n' or EOF.");
  }
  stream.get();
  return buffer;
}

/// Parse a single instruction.
/// <PARAM> = <NUMBER> OR <LABEL> OR <REGISTER>
/// <NAME> AND ':' AND ((<PARAM> AND ',') OR <PARAM>)* AND ';'
std::expected<Inst, std::string> parser::impl::parse_instruction(std::istream& stream) {
  const auto result_name = parse_name(stream);
  if (!result_name) {
    return std::unexpected(result_name.error());
  }
  auto result = Inst(result_name.value());
  skip_whitespaces(stream);
  if (stream.peek() == ';') {
    stream.get();
    return result;
  } else if (stream.peek() != ':') {
    return std::unexpected("Error parsing instruction, expected ':'.");
  }
  stream.get();
  while (stream.good()) {
    skip_whitespaces(stream);
    if (stream.peek() == ';') {
      break;
    } else if (stream.peek() == '-' || is_digit(stream.peek())) {
      const auto parse_number_result = parse_number(stream);
      if (!parse_number_result) {
        return std::unexpected(parse_number_result.error());
      }
      result.params.push_back(parse_number_result.value());
    } else if (stream.peek() == '$') {
      const auto parse_register_result = parse_register(stream);
      if (!parse_register_result) {
        return std::unexpected(parse_register_result.error());
      }
      result.params.push_back(parse_register_result.value());
    } else if (stream.peek() == '@') {
      const auto parse_label_result = parse_label(stream);
      if (!parse_label_result) {
        return std::unexpected(parse_label_result.error());
      }
      result.params.push_back(parse_label_result.value());
    } else {
      return std::unexpected("Error parsing instruction, unkown parameter type.");
    }
    skip_whitespaces(stream);
    // There are more arguments.
    if (stream.peek() == ',') {
      stream.get();
      continue;
    }
    // Potentially no more arguments.
    break;
  }
  if (stream.get() != ';') {
    return std::unexpected("Error parsing instruction, expected ';'.");
  }
  return result;
}

/// Parse a complete stream and return the parsed instructions.
std::expected<std::vector<sentence>, std::string> parser::parse_stream(std::istream& stream) {
  std::vector<sentence> parser_result;
  while (stream.good()) {
    skip_whitespaces(stream);
    if (stream.peek() == '#') {
      const auto result = impl::parse_comment(stream);
      if (!result) {
        return std::unexpected(result.error());
      }
    } else if (is_caps(stream.peek())) {
      const auto result = impl::parse_instruction(stream);
      if (!result) {
        return std::unexpected(result.error());
      }
      parser_result.push_back(result.value());
    } else if (stream.peek() == '@') {
      const auto result = impl::parse_label(stream);
      if (!result) {
        return std::unexpected(result.error());
      }
      skip_whitespaces(stream);
      if (stream.peek() != ';') {
        return std::unexpected("Error parsing label, expected ';'");
      }
      stream.get();
      parser_result.push_back(result.value());
    } else if (stream.eof()) {
      break;
    } else {
      return std::unexpected("Error parsing, found unexpected character");
    }
  }
  return parser_result;
}
