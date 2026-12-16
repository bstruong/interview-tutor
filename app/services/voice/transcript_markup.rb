# frozen_string_literal: true

module Voice
  # Coach transcript HTML: fenced ```ruby blocks → .tok-* spans (same classes as
  # CodeMirror classHighlighter). Prose escaped; panel stays read-only.
  #
  # Homelab LLMs often jam the opener (` ```rubydef `); normalize before parse.
  class TranscriptMarkup
    FENCE = /^```(\w*)\r?\n([\s\S]*?)^```[ \t]*\r?$/m
    # Known Ruby fence tags glued to code (no newline after lang).
    JAMMED_OPEN = /```(ruby|rb)(?!\r?\n|`)/i
    RUBY_LANGS = %w[ruby rb].freeze
    KEYWORDS = %w[
      def end class module if elsif else unless while until for do begin rescue
      ensure return yield self nil true false and or not next break case when
      then in attr_reader attr_writer attr_accessor require require_relative
      include extend private protected public
    ].freeze

    def self.call(text) = new(text).call
    def initialize(text) = @text = text.to_s

    def call
      return "".html_safe if @text.blank?

      text = normalize_jammed_fences(@text)
      html, pos = +"", 0
      text.scan(FENCE) do
        m = Regexp.last_match
        html << prose(text[pos...m.begin(0)])
        lang = (m[1].presence || "ruby").downcase
        code = m[2].to_s.sub(/\n\z/, "")
        body = RUBY_LANGS.include?(lang) ? tok(code) : ERB::Util.html_escape(code)
        html << %(<pre class="voice-transcript__code" data-lang="#{ERB::Util.html_escape(lang)}"><code>#{body}</code></pre>)
        pos = m.end(0)
      end
      (html << prose(text[pos..])).html_safe
    end

    private

    # ```rubydef… / ```rbputs… → insert newline so FENCE can match.
    def normalize_jammed_fences(text)
      text.gsub(JAMMED_OPEN, "```\\1\n")
    end

    def prose(chunk)
      chunk.blank? ? "" : ERB::Util.html_escape(chunk).gsub("\n", "<br>\n")
    end

    def tok(code)
      rx = /
        (?<comment>\#[^\n]*) |
        (?<string>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*') |
        (?<keyword>\b(?:#{KEYWORDS.join("|")})\b) |
        (?<number>\b\d+(?:\.\d+)?\b) |
        (?<ident>\b[A-Za-z_]\w*\b) |
        (?<other>[^\s\#"'A-Za-z_\d]+|\s+)
      /x
      html = +""
      code.to_s.scan(rx) do
        m, chunk = Regexp.last_match, Regexp.last_match[0]
        klass = if m[:comment] then "tok-comment"
        elsif m[:string] then "tok-string"
        elsif m[:keyword] then (%w[def class module].include?(chunk) ? "tok-keyword tok-definition" : "tok-keyword")
        elsif m[:number] then "tok-number"
        elsif m[:ident] then "tok-variableName"
        end
        html << (klass ? %(<span class="#{klass}">#{ERB::Util.html_escape(chunk)}</span>) : ERB::Util.html_escape(chunk))
      end
      html.html_safe
    end
  end
end
