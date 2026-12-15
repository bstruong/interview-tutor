# frozen_string_literal: true

module Voice
  # Local regex PII scrub for spoken transcripts (mirrors spikes/pii/redact.py).
  class PiiScrub
    Result = Data.define(:text, :kinds)

    EMAIL = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b/
    PHONE = /(?<!\w)(?:\+?1[-.\s]?)?(?:\(?\d{3}\)?[-.\s]?)\d{3}[-.\s]?\d{4}(?!\w)/
    COMPANY = /\b(?:Acme(?:\s+Corp)?|Globex(?:\s+Inc)?|Initech|Umbrella\s+Labs)\b/i
    URL = %r{https?://[^\s]+}i

    RULES = [
      [ :email, EMAIL, "[EMAIL]" ],
      [ :phone, PHONE, "[PHONE]" ],
      [ :company, COMPANY, "[COMPANY]" ],
      [ :url, URL, "[URL]" ]
    ].freeze

    def self.call(text) = new(text).call

    def initialize(text) = @text = text.to_s

    def call
      kinds = []
      out = @text.dup
      RULES.each do |kind, rx, repl|
        next unless out.match?(rx)
        kinds << kind
        out.gsub!(rx, repl)
      end
      Result.new(text: out, kinds:)
    end
  end
end
