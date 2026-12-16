# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module Voice
  # Env STT: Homelab http, Cloud/CI stub (explicit). No silent StubStt default.
  module Stt
    class ConfigurationError < StandardError; end

    # POST raw audio → {"text":"..."}. Homelab: CPU faster-whisper at VOICE_STT_URL.
    class Http
      class Error < StandardError; end
      class DefaultTransport
        def post_audio(url, pcm)
          uri = URI(url)
          Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
            req = Net::HTTP::Post.new(uri)
            req["Content-Type"] = "application/octet-stream"
            req["Accept"] = "application/json"
            req.body = pcm
            res = http.request(req)
            raise Error, "STT HTTP #{res.code}" unless res.is_a?(Net::HTTPSuccess)
            JSON.parse(res.body).fetch("text")
          end
        end
      end

      def initialize(url:, transport: DefaultTransport.new) = (@url, @transport = url, transport)
      def transcribe(pcm, sample_rate: 16_000)
        raise ArgumentError, "pcm required" if pcm.nil?
        text = @transport.post_audio(@url, pcm).to_s.strip
        raise Error, "empty STT transcript" if text.blank?
        text
      end
    end

    def self.build(env: ENV, transport: nil)
      case env["VOICE_STT_BACKEND"].to_s.strip
      when "stub" then StubStt.new
      when "http"
        url = env["VOICE_STT_URL"].presence
        raise ConfigurationError, "VOICE_STT_URL required when VOICE_STT_BACKEND=http" if url.blank?
        raise ConfigurationError, "hosted STT refused — use local <stt-endpoint>" if Ai::Egress::HostedUrlGuard.hosted?(url)
        Http.new(url:, transport: transport || Http::DefaultTransport.new)
      when ""
        raise ConfigurationError, "VOICE_STT_BACKEND required (stub Cloud/CI, http Homelab)"
      else
        raise ConfigurationError, "unknown VOICE_STT_BACKEND=#{env['VOICE_STT_BACKEND'].inspect}"
      end
    end
  end
end
