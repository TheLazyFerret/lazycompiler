//! Test file for the parser unit.

#define BOOST_TEST_MODULE parser_test
#include <boost/test/unit_test.hpp>

#include <sstream>
#include <string>

#include "parser/parser.hpp"

using namespace parser;
using namespace parser::impl;

BOOST_AUTO_TEST_CASE(parser_number_1) {
  const std::string t1 = "27472";
  const std::string t2 = "-5737";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_number(stream1);
  const auto result2 = parse_number(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result1.value() == 27472);
  BOOST_TEST(result2.has_value() == true);
  BOOST_TEST(result2.value() == -5737);
}

BOOST_AUTO_TEST_CASE(parser_number_2) {
  const std::string t1 = "-";
  const std::string t2 = "032892";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_number(stream1);
  const auto result2 = parse_number(stream2);

  BOOST_TEST(result1.has_value() == false);
  BOOST_TEST(result2.has_value() == true);
  BOOST_TEST(result2.value() == 0);
}

BOOST_AUTO_TEST_CASE(parse_label_1) {
  const std::string t1 = "@perro";
  const std::string t2 = "@fhe_hd12";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_label(stream1);
  const auto result2 = parse_label(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result1.value() == "perro");
  BOOST_TEST(result2.has_value() == true);
  BOOST_TEST(result2.value() == "fhe_hd12");
}

BOOST_AUTO_TEST_CASE(parse_label_2) {
  const std::string t1 = "@";
  const std::string t2 = "@@@@";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_label(stream1);
  const auto result2 = parse_label(stream2);

  BOOST_TEST(result1.has_value() == false);
  BOOST_TEST(result2.has_value() == false);
}

BOOST_AUTO_TEST_CASE(parse_register_1) {
  const std::string t1 = "$5";
  const std::string t2 = "$0";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_register(stream1);
  const auto result2 = parse_register(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result1.value() == 5);
  BOOST_TEST(result2.has_value() == true);
  BOOST_TEST(result2.value() == 0);
}

BOOST_AUTO_TEST_CASE(parse_register_2) {
  const std::string t1 = "$-5";
  const std::string t2 = "$";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_register(stream1);
  const auto result2 = parse_register(stream2);

  BOOST_TEST(result1.has_value() == false);
  BOOST_TEST(result2.has_value() == false);
}

BOOST_AUTO_TEST_CASE(parse_name_1) {
  const std::string t1 = "INST1";
  const std::string t2 = "INSTLALALA2";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_name(stream1);
  const auto result2 = parse_name(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result1.value() == "INST1");
  BOOST_TEST(result2.has_value() == true);
  BOOST_TEST(result2.value() == "INSTLALALA2");
}

BOOST_AUTO_TEST_CASE(parse_name_2) {
  const std::string t1 = "sha";
  const std::string t2 = "1SHS";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_name(stream1);
  const auto result2 = parse_name(stream2);

  BOOST_REQUIRE(result1.has_value() == false);
  BOOST_REQUIRE(result2.has_value() == false);
}

BOOST_AUTO_TEST_CASE(parse_instruction_1) {
  const std::string t1 = "INS2T :    4939    ,    $84    , @label     ;  ";
  std::stringstream stream1(t1);

  const auto result = parse_instruction(stream1);

  BOOST_REQUIRE(result.has_value());

  BOOST_TEST(result->inst_name == "INS2T");
  BOOST_REQUIRE_EQUAL(result->params.size(), 3);

  BOOST_TEST(std::get<std::int16_t>(result->params[0]) == 4939);
  BOOST_TEST(std::get<unsigned char>(result->params[1]) == static_cast<unsigned char>(84));
  BOOST_TEST(std::get<std::string>(result->params[2]) == "label");
}

BOOST_AUTO_TEST_CASE(parse_instruction_2) {
  const std::string t1 = "INST1                       ;";
  const std::string t2 = ";";
  const std::string t3 = "IN";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);
  std::stringstream stream3(t3);

  const auto result1 = parse_instruction(stream1);
  const auto result2 = parse_instruction(stream2);
  const auto result3 = parse_instruction(stream3);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result2.has_value() == false);
  BOOST_TEST(result3.has_value() == false);
}

BOOST_AUTO_TEST_CASE(parse_comment_1) {
  const std::string t1 = "# cvuhciehuiochev hveruih h84r4y \n";
  const std::string t2 = "#\n";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_comment(stream1);
  const auto result2 = parse_comment(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result2.has_value() == true);
}

BOOST_AUTO_TEST_CASE(parse_comment_2) {
  const std::string t1 = "# cvuhciehuiochev hveruih h84r4y";
  const std::string t2 = "#";
  std::stringstream stream1(t1);
  std::stringstream stream2(t2);

  const auto result1 = parse_comment(stream1);
  const auto result2 = parse_comment(stream2);

  BOOST_TEST(result1.has_value() == true);
  BOOST_TEST(result2.has_value() == true);
}

BOOST_AUTO_TEST_CASE(parse_stream_1) {
  const std::string t1 = R"(
    INST1     :$3, 48383, @label;
    INST2:       $84, -111, @perro, @gato;
    # This is a commment)";
  std::stringstream stream1(t1);

  const auto result1 = parse_stream(stream1);

  BOOST_REQUIRE(result1.has_value());

  BOOST_TEST(result1.value().size() == 2);
}

BOOST_AUTO_TEST_CASE(parse_stream_2) {
  const std::string t1 = R"(
    INST1     :$3, 48383, @label;
    @onelabel;
    @another_label      
    ;
    INST2:       $84, -111, @perro, @gato;
    @label1 ;
    # This is a commment
  )";
  std::stringstream stream1(t1);

  const auto result1 = parse_stream(stream1);

  BOOST_REQUIRE(result1.has_value());

  BOOST_TEST(result1.value().size() == 5);
}
