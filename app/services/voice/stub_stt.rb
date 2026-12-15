# frozen_string_literal: true

module Voice
  # Deterministic STT for Cloud/CI — never loads a real model; mirrors spikes StubStt.
  class StubStt
    DEFAULT = "I am stuck on the hash-map approach for two sum."

    def initialize(text: DEFAULT) = @text = text

    def transcribe(pcm, sample_rate: 16_000)
      raise ArgumentError, "pcm required" if pcm.nil?
      # Intentional: Cloud stub ignores PCM bytes / rate (Homelab uses real STT).
      _ = [ pcm.bytesize, sample_rate ]
      @text
    end
  end
end
