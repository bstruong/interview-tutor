# frozen_string_literal: true

module Typing
  # Fixed easy DSA prompt for Bet D typing coach smoke. Original copy only.
  class ProblemFixture
    SLUG = "two-sum-indices"

    Prompt = Data.define(:slug, :title, :statement, :starter)

    FIXTURE = Prompt.new(
      slug: SLUG,
      title: "Two Sum Indices",
      statement: <<~TEXT.squish,
        Given an array of integers nums and an integer target, return the two
        distinct indices whose values add up to target. Exactly one solution
        exists. Prefer an O(n) approach. Type your solution in the editor —
        the coach reads your live buffer; nothing is executed.
      TEXT
      starter: <<~RUBY
        # frozen_string_literal: true

        # @param nums [Array<Integer>]
        # @param target [Integer]
        # @return [Array<Integer>] two indices
        def two_sum(nums, target)
          # Your approach here
        end
      RUBY
    )

    def self.default = FIXTURE

    def self.fetch(slug = SLUG)
      raise ArgumentError, "unknown typing fixture: #{slug}" unless slug.to_s == SLUG
      FIXTURE
    end
  end
end
