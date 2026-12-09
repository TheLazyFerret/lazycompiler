# Module CMakeLists.txt

# Name of the unit.
set(UNIT_NAME constants)

# Add the library.
add_library(${UNIT_NAME} INTERFACE)

# The C++ standard used (shared by all the project).
target_compile_features(${UNIT_NAME} INTERFACE ${CPP_VERSION})

# Public headers.
target_include_directories(${UNIT_NAME} INTERFACE 
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/..>
)
