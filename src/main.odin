//! Entry point of the project.

package main

import "core:fmt"

import "./parser"

foo :: struct {
  number: u8,
  slice: []u8,
}

bar :: proc(f: ^foo) {
  some := f.slice
  aux := &f.number

  aux^ = aux^ * aux^
}

a :: proc (p : proc(a, b: int) -> bool) {
	
}

main :: proc() {
	data := "INSTR1 : dun, ejw, 3843, $hdhe, gheruw"
	
}
