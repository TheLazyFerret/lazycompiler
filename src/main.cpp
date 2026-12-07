/// Main program file.

#include <cstdlib>
#include <fstream>
#include <iostream>

#include "parser/parser.hpp"

int main(/* int argc, char** argv */) {
  std::ifstream file("example.txt");
  if (!file.is_open()) {
    std::cout << "Error opening file" << std::endl;
    return EXIT_FAILURE;
  }
  const auto parser_result = parser::parse_stream(file);
  if (!parser_result) {
    std::cout << parser_result.error() << std::endl;
    return EXIT_FAILURE;
  }
  for (const auto& sent : parser_result.value()) {
    if (sent.index() == 0) {
      std::cout << std::get<parser::Inst>(sent).inst_name << std::endl;
    } else {
      std::cout << "@" << std::get<std::string>(sent) << std::endl;
    }
  }
  return EXIT_SUCCESS;
}
