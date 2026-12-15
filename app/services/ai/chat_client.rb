# frozen_string_literal: true

require "json"

module Ai
  # Streams POST <llm-endpoint>/v1/chat/completions. Injectable transport for CI fixtures.
  class ChatClient
    def initialize(base_url:, model:, transport:)
      @base_url, @model, @transport = base_url.to_s.delete_suffix("/"), model, transport
    end

    def self.from_configuration(config, transport:)
      config.require_llm!
      new(base_url: config.llm_base_url, model: config.llm_model, transport:)
    end

    def stream_chat(messages:)
      text = +""
      @transport.post_sse("#{@base_url}/chat/completions", { model: @model, messages:, stream: true }) do |event|
        break if event == "[DONE]"
        delta = JSON.parse(event).dig("choices", 0, "delta", "content")
        next if delta.blank?
        text << delta
        yield delta if block_given?
      end
      text
    end
  end
end
