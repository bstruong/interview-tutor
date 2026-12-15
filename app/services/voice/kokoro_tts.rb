# frozen_string_literal: true

module Voice
  # Sentence-chunk Kokoro practice TTS. Default bf_isabella on CPU; never acquires GPU lease.
  class KokoroTts
    PIN = "kokoro-onnx==0.6.1"
    LANG = "en-gb"
    DEFAULT_VOICE = "bf_isabella"
    ALT_VOICE = "bf_emma"
    SENTENCE = /(?<=[.!?])\s+/

    Chunk = Data.define(:text, :sample_count, :sample_rate)

    class StubEngine
      SAMPLE_RATE = 24_000
      def create(text, voice:, speed: 1.0, lang: LANG)
        _ = [ voice, speed, lang ]
        [ Array.new([ 40, 40 * text.split.size ].max, 0.0), SAMPLE_RATE ]
      end
    end

    def self.stub(voice: DEFAULT_VOICE) = new(StubEngine.new, voice:)

    def initialize(engine, voice: DEFAULT_VOICE)
      unless [ DEFAULT_VOICE, ALT_VOICE ].include?(voice)
        raise ArgumentError, "practice voice must be #{DEFAULT_VOICE} or #{ALT_VOICE}"
      end
      @engine, @voice = engine, voice
    end

    def synthesize(text)
      split_sentences(text).map do |sentence|
        samples, rate = @engine.create(sentence, voice: @voice, speed: 1.0, lang: LANG)
        Chunk.new(text: sentence, sample_count: samples.size, sample_rate: Integer(rate))
      end
    end

    def split_sentences(text)
      parts = text.to_s.strip.split(SENTENCE).map(&:strip).reject(&:empty?)
      parts.presence || (text.to_s.strip.empty? ? [] : [ text.to_s.strip ])
    end
  end
end
