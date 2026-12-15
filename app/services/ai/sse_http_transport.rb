# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module Ai
  # Streams SSE from a local OpenAI-compatible endpoint. Injectable for CI fixtures.
  class SseHttpTransport
    def post_sse(url, body)
      uri = URI(url)
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
        request = Net::HTTP::Post.new(uri)
        request["Content-Type"] = "application/json"
        request["Accept"] = "text/event-stream"
        request.body = JSON.generate(body)
        http.request(request) do |response|
          raise "LLM HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)
          buffer = +""
          response.read_body do |chunk|
            buffer << chunk
            while (idx = buffer.index("\n"))
              line = buffer.slice!(0..idx).strip
              next unless line.start_with?("data:")
              yield line.delete_prefix("data:").strip
            end
          end
        end
      end
    end
  end
end
