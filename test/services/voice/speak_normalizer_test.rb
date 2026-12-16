# frozen_string_literal: true

require "test_helper"

class Voice::SpeakNormalizerTest < ActiveSupport::TestCase
  CASES = [
    [ "$O(n)$", "oh of n" ],
    [ "O(n)", "oh of n" ],
    [ "O(1)", "oh of one" ],
    [ "O(n log n)", "oh of n log n" ],
    [ "O(n^2)", "oh of n squared" ],
    [ "O(n²)", "oh of n squared" ],
    [ "O(n^3)", "oh of n cubed" ],
    [ "O(log n)", "oh of log n" ],
    [ "O(2^n)", "oh of two to the n" ],
    [ "O(n!)", "oh of n factorial" ],
    [ "\\(O(n)\\)", "oh of n" ],
    [ "Prefer $O(n)$ over $O(n^2)$.", "Prefer oh of n over oh of n squared." ],
    [ "Keep $x=1$ plain.", "Keep x=1 plain." ],
    [ "No complexity here.", "No complexity here." ],
    [ "Try `nums[i]`.", "Try nums at i." ],
    [ "Use `hash[key] ||= []`.", "Use hash at key or equals." ],
    [ "Map with `k => v`.", "Map with k maps to v." ],
    [ "Call `two_sum`.", "Call two sum." ],
    [ "Reach for `@seen`.", "Reach for instance seen." ],
    [ "Pass `:target`.", "Pass symbol target." ],
    [
      "Prefer:\n```ruby\ndef two_sum(nums, target)\n  seen = {}\nend\n```\nnext.",
      "Prefer: def two sum nums target seen end next."
    ]
  ].freeze

  test "table-driven Big-O, LaTeX, and spoken code forms" do
    CASES.each do |input, expected|
      assert_equal expected, Voice::SpeakNormalizer.call(input), "input=#{input.inspect}"
    end
  end
end
