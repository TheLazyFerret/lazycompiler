# Module CMakeLists.txt

# Name of the unit.
set(UNIT_NAME analyzer)

# Add the library.
add_library(${UNIT_NAME} STATIC 
  ${CMAKE_CURRENT_SOURCE_DIR}/${UNIT_NAME}.cpp
)

# Compilation warnings and stuff.
target_compile_options(${UNIT_NAME} PRIVATE
  -Wall
  -Wextra
  -pedantic
)

# Link the necesary units.
target_link_libraries(${UNIT_NAME} PUBLIC
  parser
  instruction
  constants
)

# The C++ standard used (shared by all the project).
target_compile_features(${UNIT_NAME} PUBLIC ${CPP_VERSION})

# Public headers.
target_include_directories(${UNIT_NAME} PUBLIC 
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/..>
)
