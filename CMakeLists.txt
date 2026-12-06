### Main CMakeLists.txt of the project.
cmake_minimum_required(VERSION 3.30)

# Project declaration.
project(project_name
  VERSION 0.0
  LANGUAGES CXX
)

# Create the compile_commands.json (mostly for clangd).
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Set the c++ version of the project.
set(CPP_VERSION cxx_std_20)

# Create an option for enabling testing.
option(TESTING "Enable test compilation" OFF)

# Add the units directories.
add_subdirectory(src/unit)

# Main executable of the program.
add_executable(${PROJECT_NAME} src/main.cpp)

# Link with all the necessary units.
target_link_libraries(${PROJECT_NAME} PRIVATE unit)

# Compilation options.
target_compile_options(${PROJECT_NAME} PRIVATE
  -Wall
  -Wextra 
  -pedantic 
)

# Use the c++20 standard.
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
  add_subdirectory(test/unit)
endif()

