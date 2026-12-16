# frozen_string_literal: true

module Voice
  # Speakable rewrite for Kokoro TTS only. Display/persist keep raw coach text.
  #
  # Scheme: phonetic "oh of …" (not "linear/constant time") so Big-O forms stay
  # audible when the coach contrasts complexities.
  class SpeakNormalizer
    INNER = [
      [ /\A1\z/, "one" ],
      [ /\An\s*\^\s*2\z/i, "n squared" ],
      [ /\An²\z/i, "n squared" ],
      [ /\An\s*\^\s*3\z/i, "n cubed" ],
      [ /\An³\z/i, "n cubed" ],
      [ /\A2\s*\^\s*n\z/i, "two to the n" ],
      [ /\An!\z/i, "n factorial" ],
      [ /\An\s+log\s+n\z/i, "n log n" ],
      [ /\Alog\s+n\z/i, "log n" ],
      [ /\An\z/i, "n" ]
    ].freeze

    # Optional $…$ or \(…\) wrapping a single O(…) token.
    BIG_O = /
      (?:\$|\\\()?
      O\s*\(\s*
      (
        1 |
        n\s*\^\s*[23] | n[²³] |
        2\s*\^\s*n |
        n! |
        n\s+log\s+n |
        log\s+n |
        n
      )
      \s*\)
      (?:\$|\\\))?
    /ix

    MATH_DOLLAR = /\$([^$\n]{1,80})\$/
    MATH_PAREN = /\\\(([^\\]*)\\\)/
    MATH_BRACK = /\\\[([^\\]*)\\\]/

    def self.call(text) = new(text).call

    def initialize(text) = @text = text.to_s

    def call
      out = @text.dup
      out.gsub!(BIG_O) { "oh of #{spoken_inner(Regexp.last_match(1))}" }
      out.gsub!(MATH_DOLLAR, '\1')
      out.gsub!(MATH_PAREN, '\1')
      out.gsub!(MATH_BRACK, '\1')
      out.gsub!(/\s+/, " ")
      out.strip
    end

    private

    def spoken_inner(body)
      INNER.each { |rx, spoken| return spoken if body.match?(rx) }
      body
    end
  end
end
