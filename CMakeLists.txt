### Main CMakeLists.txt of the project.
cmake_minimum_required(VERSION 3.30)

# Project declaration.
project(lazycompiler
  VERSION 0.0
  LANGUAGES CXX
)

# Create the compile_commands.json (mostly for clangd).
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Set the c++ version of the project.
set(CPP_VERSION cxx_std_23)

# Create an option for enabling testing.
option(TESTING "Enable test compilation" OFF)

# Add the units directories.
add_subdirectory(src/constants)
add_subdirectory(src/parser)
add_subdirectory(src/analyzer)
add_subdirectory(src/instruction)

# Main executable of the program.
add_executable(${PROJECT_NAME} src/main.cpp)

# Compilation options.
target_compile_options(${PROJECT_NAME} PRIVATE
  -Wall
  -Wextra 
  -pedantic 
)

# Target the libraries created.
target_link_libraries(${PROJECT_NAME} PRIVATE parser)

# Use the standard specified by CPP_VERSION.
target_compile_features(${PROJECT_NAME} PRIVATE ${CPP_VERSION})

# Macro definitions for the program.
target_compile_definitions(${PROJECT_NAME} PRIVATE
  PROJECT_VERSION="${PROJECT_VERSION}" # Version of the program.
)

# Testing.
if (TESTING)
  # Generate the necessary metadata for using ctest.
  enable_testing()
  # Ensure the Boost library for testing exist.
  find_package(Boost COMPONENTS unit_test_framework REQUIRED)
  # Add the testing subdirectories.
  add_subdirectory(test/parser)
endif()

