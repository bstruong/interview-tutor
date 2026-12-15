# frozen_string_literal: true

require "test_helper"

class Typing::ProblemFixtureTest < ActiveSupport::TestCase
  test "default easy DSA fixture has original prompt and starter" do
    problem = Typing::ProblemFixture.default
    assert_equal "two-sum-indices", problem.slug
    assert_includes problem.title, "Two Sum"
    assert_includes problem.statement, "live buffer"
    assert_includes problem.starter, "def two_sum"
  end

  test "unknown slug fails closed" do
    assert_raises(ArgumentError) { Typing::ProblemFixture.fetch("missing") }
  end
end
