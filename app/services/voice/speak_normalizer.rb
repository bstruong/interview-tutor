# frozen_string_literal: true

module Voice
  # Speakable rewrite for Kokoro TTS only. Display/persist keep raw coach text.
  #
  # Big-O: phonetic "oh of …". Code fences / inline backticks: identifiers and
  # Ruby operators spoken as words — never letter-by-letter punctuation.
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

    FENCE = /```(?:\w*)\r?\n?(.*?)```/m
    INLINE = /`([^`\n]+)`/
    MATH_DOLLAR = /\$([^$\n]{1,80})\$/
    MATH_PAREN = /\\\(([^\\]*)\\\)/
    MATH_BRACK = /\\\[([^\\]*)\\\]/

    # Longer operators first so ||= beats ||, etc. Escape | — bare || is alternation.
    # Spoken forms use spaces (never underscores) so later _→space does not mangle them.
    OPS = [
      [ /\|\|=/, " or equals " ],
      [ /&&/, " and " ],
      [ /\|\|/, " or " ],
      [ /=>/, " maps to " ],
      [ /==/, " equals " ],
      [ /!=/, " not equals " ],
      [ /<=/, " less or equal " ],
      [ />=/, " greater or equal " ],
      [ /<<</, " heredoc " ],
      [ /<</, " shovel " ],
      [ /\.\.\./, " to " ],
      [ /\.\./, " through " ]
    ].freeze

    def self.call(text) = new(text).call

    def initialize(text) = @text = text.to_s

    def call
      out = @text.dup
      return "" if out.blank?

      out.gsub!(FENCE) { " #{speak_code(Regexp.last_match(1))} " }
      out.gsub!(INLINE) { speak_code(Regexp.last_match(1)) }
      out = speak_plain(out)
      out = out.to_s.gsub(/\s+/, " ")
      out.strip
    end

    private

    def speak_plain(text)
      out = text.to_s.dup
      out.gsub!(BIG_O) { "oh of #{spoken_inner(Regexp.last_match(1))}" }
      out.gsub!(MATH_DOLLAR, '\1')
      out.gsub!(MATH_PAREN, '\1')
      out.gsub!(MATH_BRACK, '\1')
      out
    end

    def speak_code(code)
      s = speak_plain(code)
      OPS.each { |rx, spoken| s.gsub!(rx, spoken) }
      s.gsub!(/@(\w+)/, ' instance \1 ')
      s.gsub!(/:(\w+)/, ' symbol \1 ')
      s.gsub!(/\[([^\]]+)\]/, ' at \1 ')
      s.gsub!(/#\{/, " interpolated ")
      s.gsub!(/#.*$/, " ") # line comments
      s.gsub!(/_/, " ")
      # Escape \#\{\} — bare #\{} inside // is Ruby interpolation, not literals.
      s.gsub!(%r{[.#\{\}()\[\],;:=\\"'%+\-*/<>?!^~|&]}, " ")
      # Never chain on gsub! — it returns nil when there is no match (e.g. single token).
      s = s.to_s.gsub(/\s+/, " ")
      s.strip
    end

    def spoken_inner(body)
      body = body.to_s
      INNER.each { |rx, spoken| return spoken if body.match?(rx) }
      body
    end
  end
end
