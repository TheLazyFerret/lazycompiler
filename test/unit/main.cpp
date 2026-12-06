//! Example unit test.

#define BOOST_TEST_MODULE module_test
#include <boost/test/unit_test.hpp>

#include "unit/unit.hpp"

BOOST_AUTO_TEST_CASE(example_test_function) {
  
  BOOST_TEST(unit::func() == true);

} /// BOOST_AUTO_TEST_CASE
