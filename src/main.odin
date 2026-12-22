//! Entry point of the project.

package main

import "core:fmt"
import "core:os"

import "./parser"
import "./analyzer"

main :: proc() {
  data, data_err := os.read_entire_file("example.txt", context.allocator)
  if data_err != nil {
    fmt.printfln("Error opening file: {}", data_err)
    return
  }
  defer delete(data)

  parse_result, parse_error := parser.parse(data)
  if parse_error != nil {
    fmt.printfln("Error parsing file: {}", parse_error)
    return
  }
  defer parser.delete_parser_result(parse_result)
  for sentence in parse_result {
    fmt.println(sentence)
  }

  analyze_result, analyze_error := analyzer.analyze(parse_result)
  if analyze_error != nil {
  	fmt.printfln("Error analyzing the file: {}", analyze_error)
   return
  }
  defer analyzer.delete_analyzer_output(analyze_result)
  for instr in analyze_result.instructions {
  	fmt.println(instr)
  }
}
