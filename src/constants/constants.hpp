//! Constants and typedef used by the parser.

#pragma once

#include <cstdint>

namespace constants {

/// Number of register of the target.
constexpr std::size_t NUMBER_OF_REGISTER = 16;

/// Represents the index of the register.
using reg_t = std::uint8_t;

/// Represents the width of the register.
using number_t = std::int16_t;

/// Represents the width of the direction bus.
using label_t = std::uint16_t;

} // namespace constants
