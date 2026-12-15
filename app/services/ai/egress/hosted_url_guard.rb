# frozen_string_literal: true

module Ai
  module Egress
    # Bet D kill-switch helper: refuse public hosted chat APIs.
    # Lives under egress/ so the invariant scanner allows vendor host names here.
    # Homelab private DNS / <llm-endpoint> placeholders are allowed.
    module HostedUrlGuard
      HOSTED = Regexp.union(
        /api\.openai\.com/i,
        /api\.anthropic\.com/i,
        /generativelanguage\.googleapis\.com/i,
        /api\.cohere\.ai/i,
        /api\.groq\.com/i,
        /api\.mistral\.ai/i,
        /openrouter\.ai/i
      )

      def self.hosted?(url)
        url.present? && HOSTED.match?(url.to_s)
      end
    end
  end
end
