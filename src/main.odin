//! Entry point of the project.

package main

import "core:fmt"

foo :: struct {
  number: u8,
  slice: []u8,
}

bar :: proc(f: ^foo) {
	some := f.slice
	aux := &f.number

	aux^ = aux^ * aux^
}

main :: proc() {
	str := string("INSTR1   ")
  slice := transmute([]u8)str

  fmt.println(raw_data(str))
  fmt.println(raw_data(slice))

  fmt.println(size_of(str))
  fmt.println(size_of([]u8))
}