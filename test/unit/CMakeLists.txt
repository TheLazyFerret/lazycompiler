### CMakeLists.txt template for a module.

# Set the name of the test.
set(TEST_NAME unit_test)

# Add the test source file.
add_executable(${TEST_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/main.cpp)

# Link the Boost test library and the target to test.
target_link_libraries(${TEST_NAME} PRIVATE
  Boost::unit_test_framework
  unit
)

# Set C++20 for the test.
target_compile_features(${TEST_NAME} PRIVATE ${CPP_VERSION})

# Add the test to cmake.
add_test(NAME ${TEST_NAME} 
  COMMAND ${TEST_NAME}
)
