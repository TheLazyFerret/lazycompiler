### CMakeLists.txt for the parser tests.

# Set the name of the test.
set(TEST_NAME parser_test)

# Add the test source file.
add_executable(${TEST_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/parser_test.cpp)

# Link the Boost test library and the target to test.
target_link_libraries(${TEST_NAME} PRIVATE
  Boost::unit_test_framework
  parser
)

# Set C++20 for the test.
target_compile_features(${TEST_NAME} PRIVATE ${CPP_VERSION})

# Add the test to cmake.
add_test(NAME ${TEST_NAME} 
  COMMAND ${TEST_NAME}
)
