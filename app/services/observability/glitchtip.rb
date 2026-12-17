# frozen_string_literal: true

module Observability
  # GlitchTip (Sentry protocol). Off unless SENTRY_DSN set. Scrubs PII/transcripts/audio paths.
  module Glitchtip
    SENSITIVE_KEY = /\A(?:pcm|audio|learner_text|coach_text|transcript|password|passw|email|token|secret|_key)\z/i
    AUDIO_PATH = %r{[^\s"']+\.(?:webm|wav|ogg|oga|m4a|mp3|pcm|flac)\b}i
    REDACTED = "[filtered]"
    module_function

    def enabled?(env = ENV) = env["SENTRY_DSN"].to_s.strip.present?

    def scrub_event(event)
      return event unless event
      event.extra = scrub_value(event.extra) if event.respond_to?(:extra=)
      scrub_request!(event)
      if event.respond_to?(:exception) && event.exception.is_a?(Hash)
        Array(event.exception[:values] || event.exception["values"]).each do |item|
          next unless item.is_a?(Hash)
          key = item.key?(:value) ? :value : (item.key?("value") ? "value" : nil)
          item[key] = scrub_string(item[key].to_s) if key
        end
      end
      event.message = scrub_string(event.message) if event.respond_to?(:message) && event.message
      event
    end

    def scrub_value(value)
      case value
      when Hash then value.to_h { |k, v| [ k, SENSITIVE_KEY.match?(k.to_s) ? REDACTED : scrub_value(v) ] }
      when Array then value.map { |v| scrub_value(v) }
      when String then scrub_string(value)
      else value
      end
    end

    def scrub_string(text) = Voice::PiiScrub.call(text.to_s).text.gsub(AUDIO_PATH, REDACTED)

    def scrub_request!(event)
      req = event.respond_to?(:request) ? event.request : nil
      return unless req
      req.data = scrub_value(req.data) if req.respond_to?(:data=)
      req.query_string = scrub_string(req.query_string.to_s) if req.respond_to?(:query_string=) && req.query_string
    end
    private_class_method :scrub_request!
  end
end
