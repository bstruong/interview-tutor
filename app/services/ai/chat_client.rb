# frozen_string_literal: true

require "json"

module Ai
  # Streams POST <llm-endpoint>/v1/chat/completions. Injectable transport for CI fixtures.
  # Accumulates visible delta.content only (ignores reasoning_content).
  class ChatClient
    class EmptyContentError < StandardError; end

    # Reasoning presets burn tokens before visible content; 1024 leaves headroom.
    DEFAULT_MAX_TOKENS = 1024
    EMPTY_CONTENT_RETRIES = 1

    attr_reader :max_tokens

    def initialize(base_url:, model:, transport:, max_tokens: DEFAULT_MAX_TOKENS)
      @base_url = base_url.to_s.delete_suffix("/")
      @model, @transport = model, transport
      @max_tokens = Integer(max_tokens)
      raise ArgumentError, "max_tokens must be >= 1" if @max_tokens < 1
    end

    def self.from_configuration(config, transport:)
      config.require_llm!
      new(
        base_url: config.llm_base_url,
        model: config.llm_model,
        transport:,
        max_tokens: config.llm_max_tokens.presence || DEFAULT_MAX_TOKENS
      )
    end

    def stream_chat(messages:, &block)
      GenaiTracer.trace(model: @model, messages:) { stream_with_empty_retry(messages:, &block) }
    end

    private

    def stream_with_empty_retry(messages:, &block)
      attempts = 0
      begin
        stream_chat!(messages:, &block)
      rescue EmptyContentError
        attempts += 1
        raise if attempts > EMPTY_CONTENT_RETRIES
        retry
      end
    end

    def stream_chat!(messages:)
      text = +""
      body = { model: @model, messages:, stream: true, max_tokens: @max_tokens }
      @transport.post_sse("#{@base_url}/chat/completions", body) do |event|
        break if event == "[DONE]"
        delta = JSON.parse(event).dig("choices", 0, "delta") || {}
        # reasoning_content may arrive first; tutor only speaks visible content.
        chunk = delta["content"]
        next if chunk.blank?
        text << chunk
        yield chunk if block_given?
      end
      raise EmptyContentError, "stream ended with no visible content (raise max_tokens or use non-reasoning <coach-preset-id>)" if text.blank?
      text
    end
  end
end
