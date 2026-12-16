# frozen_string_literal: true

require "test_helper"

class Voice::KokoroTtsTest < ActiveSupport::TestCase
  test "stub chunks, playback wav, build fail-closed, kokoro inject" do
    chunks = Voice::KokoroTts.stub.synthesize("Lead with impact. Then quantify.")
    assert_equal 2, chunks.size
    assert_equal "Lead with impact.", chunks[0].text
    assert_operator chunks[0].sample_count, :>, 0
    assert_equal 24_000, chunks[0].sample_rate
    assert chunks[0].pcm_b64.present?
    assert Voice::KokoroTts.playback_b64(chunks).present?
    assert_equal "bf_isabella", Voice::KokoroTts::DEFAULT_VOICE
    assert_equal "kokoro-onnx==0.6.1", Voice::KokoroTts::PIN
    assert_raises(ArgumentError) { Voice::KokoroTts.stub(voice: "am_adam") }
    assert_raises(Voice::KokoroTts::ConfigurationError) { Voice::KokoroTts.build(env: {}) }
    assert_equal 1, Voice::KokoroTts.build(env: { "VOICE_TTS_BACKEND" => "stub" }).synthesize("Hi.").size
    err = assert_raises(Voice::KokoroTts::ConfigurationError) do
      Voice::KokoroTts.build(env: { "VOICE_TTS_BACKEND" => "kokoro" })
    end
    assert_match(/VOICE_TTS_MODEL/, err.message)
    engine = Class.new do
      def create(text, voice:, speed: 1.0, lang: "en-gb")
        _ = [ text, voice, speed, lang ]; [ [ 0.1, -0.1 ], 24_000 ]
      end
    end.new
    chunk = Voice::KokoroTts.build(
      env: { "VOICE_TTS_BACKEND" => "kokoro", "VOICE_TTS_MODEL" => "<kokoro-onnx-model-path>",
             "VOICE_TTS_VOICES" => "<kokoro-voices-bin-path>" }, engine:
    ).synthesize("Ship it.")[0]
    assert_equal 2, chunk.sample_count
    assert chunk.pcm_b64.present?
    spoken = Voice::KokoroTts.stub.synthesize("Aim for O(n) or $O(n^2)$.")[0]
    assert_equal "Aim for oh of n or oh of n squared.", spoken.text
  end
end
