# frozen_string_literal: true

require "test_helper"

class Voice::KokoroTtsTest < ActiveSupport::TestCase
  test "sentence-chunks bf_isabella on stub engine without GPU lease" do
    tts = Voice::KokoroTts.stub
    chunks = tts.synthesize("Lead with impact. Then quantify.")
    assert_equal 2, chunks.size
    assert_equal "Lead with impact.", chunks[0].text
    assert_operator chunks[0].sample_count, :>, 0
    assert_equal 24_000, chunks[0].sample_rate
    assert_equal Voice::KokoroTts::DEFAULT_VOICE, "bf_isabella"
    assert_equal "kokoro-onnx==0.6.1", Voice::KokoroTts::PIN
  end

  test "rejects non-practice voices" do
    assert_raises(ArgumentError) { Voice::KokoroTts.stub(voice: "am_adam") }
  end
end
