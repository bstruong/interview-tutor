# frozen_string_literal: true

require "base64"
require "json"
require "open3"

module Voice
  # Sentence-chunk Kokoro practice TTS. Default bf_isabella on CPU; never acquires GPU lease.
  class KokoroTts
    PIN = "kokoro-onnx==0.6.1"
    LANG = "en-gb"
    DEFAULT_VOICE = "bf_isabella"
    ALT_VOICE = "bf_emma"
    SENTENCE = /(?<=[.!?])\s+/
    CREATE_SCRIPT = "script/kokoro_onnx_create.py"

    Chunk = Data.define(:text, :sample_count, :sample_rate, :pcm_b64)

    class ConfigurationError < StandardError; end
    class EngineError < StandardError; end

    class StubEngine
      SAMPLE_RATE = 24_000
      def create(text, voice:, speed: 1.0, lang: LANG)
        _ = [ voice, speed, lang ]
        [ Array.new([ 40, 40 * text.split.size ].max, 0.0), SAMPLE_RATE ]
      end
    end

    class OnnxEngine
      def self.from_env(env)
        model, voices = env["VOICE_TTS_MODEL"].presence, env["VOICE_TTS_VOICES"].presence
        raise ConfigurationError, "VOICE_TTS_MODEL required when VOICE_TTS_BACKEND=kokoro" if model.blank?
        raise ConfigurationError, "VOICE_TTS_VOICES required when VOICE_TTS_BACKEND=kokoro" if voices.blank?
        new(model:, voices:, python: env["VOICE_TTS_PYTHON"].presence || "python3")
      end

      def initialize(model:, voices:, python: "python3") = (@model, @voices, @python = model, voices, python)

      def create(text, voice:, speed: 1.0, lang: LANG)
        script = Rails.root.join(CREATE_SCRIPT)
        raise EngineError, "missing #{CREATE_SCRIPT}" unless script.file?
        out, err, st = Open3.capture3(
          { "ONNX_PROVIDER" => "CPUExecutionProvider" }, @python, script.to_s,
          "--model", @model, "--voices", @voices, "--voice", voice, "--lang", lang, "--speed", speed.to_s,
          stdin_data: text.to_s
        )
        raise EngineError, (err.presence || out.presence || "kokoro-onnx failed") unless st.success?
        data = JSON.parse(out)
        [ Array(data.fetch("samples")).map!(&:to_f), Integer(data.fetch("sample_rate")) ]
      end
    end

    def self.stub(voice: DEFAULT_VOICE) = new(StubEngine.new, voice:)

    def self.build(env: ENV, engine: nil)
      voice = env["VOICE_TTS_VOICE"].presence || DEFAULT_VOICE
      case env["VOICE_TTS_BACKEND"].to_s.strip
      when "stub" then stub(voice:)
      when "kokoro" then new(engine || OnnxEngine.from_env(env), voice:)
      when "" then raise ConfigurationError, "VOICE_TTS_BACKEND required (stub Cloud/CI, kokoro Homelab)"
      else raise ConfigurationError, "unknown VOICE_TTS_BACKEND=#{env['VOICE_TTS_BACKEND'].inspect}"
      end
    end

    def self.playback_b64(chunks)
      return if chunks.blank?
      return chunks.first.pcm_b64 if chunks.size == 1
      rate = chunks.first.sample_rate
      pcm = chunks.map { |c| Base64.decode64(c.pcm_b64).byteslice(44..) }.join
      Base64.strict_encode64(wav_pcm16_bytes(pcm, rate))
    end

    def initialize(engine, voice: DEFAULT_VOICE)
      unless [ DEFAULT_VOICE, ALT_VOICE ].include?(voice)
        raise ArgumentError, "practice voice must be #{DEFAULT_VOICE} or #{ALT_VOICE}"
      end
      @engine, @voice = engine, voice
    end

    def synthesize(text)
      # Normalize for speech only; callers keep raw coach text for display/persist.
      split_sentences(SpeakNormalizer.call(text)).map do |sentence|
        samples, rate = @engine.create(sentence, voice: @voice, speed: 1.0, lang: LANG)
        rate = Integer(rate)
        pcm = samples.map { |f| [ [ (f * 32_767).round, -32_768 ].max, 32_767 ].min }.pack("s<*")
        Chunk.new(text: sentence, sample_count: samples.size, sample_rate: rate,
                  pcm_b64: Base64.strict_encode64(self.class.wav_pcm16_bytes(pcm, rate)))
      end
    end

    def split_sentences(text)
      parts = text.to_s.strip.split(SENTENCE).map(&:strip).reject(&:empty?)
      parts.presence || (text.to_s.strip.empty? ? [] : [ text.to_s.strip ])
    end

    def self.wav_pcm16_bytes(pcm, rate)
      [ "RIFF", 36 + pcm.bytesize, "WAVE", "fmt ", 16, 1, 1, rate, rate * 2, 2, 16, "data", pcm.bytesize ]
        .pack("a4Va4a4VvvVVvva4V") + pcm
    end
  end
end
