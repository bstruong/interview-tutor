# frozen_string_literal: true

require "test_helper"

# GWT: PCM path must not silently yield StubStt::DEFAULT when real STT configured.
class Voice::SpokenTranscriptGwtTest < ActiveSupport::TestCase
  FakeHttp = Class.new do
    def initialize(text) = @text = text
    def post_audio(_url, pcm) = (@last_pcm = pcm; @text)
  end
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    def post_sse(_u, body)
      @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
    end
  end

  setup do
    @user = users(:one)
    @lease = Ai::Lease::Session.new(
      backend: Ai::Lease::MemoryBackend.new, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "tutor-a"
    )
    @chat = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport: FixtureTransport.new(file_fixture("ai/chat_completion.sse").read), max_tokens: 512
    )
  end

  test "Given http STT When PCM Then not StubStt DEFAULT" do
    spoken = "Testing, 1 2 3 test"
    stt = Voice::Stt.build(
      env: { "VOICE_STT_BACKEND" => "http", "VOICE_STT_URL" => "http://<stt-endpoint>:8090/v1/audio" },
      transport: FakeHttp.new(spoken)
    )
    result = Voice::SpokenTurn.call(
      user: @user, buffer: "code", pcm: ("\x01\x02" * 64).b,
      lease_session: @lease, chat_client: @chat, stt:
    )
    assert_equal spoken, result.learner_text
    refute_equal Voice::StubStt::DEFAULT, result.learner_text
  end

  test "Given stub When Cloud CI Then DEFAULT explicit; unset fails closed" do
    assert_equal Voice::StubStt::DEFAULT,
                 Voice::Stt.build(env: { "VOICE_STT_BACKEND" => "stub" }).transcribe("\0".b)
    err = assert_raises(Voice::Stt::ConfigurationError) { Voice::Stt.build(env: {}) }
    assert_match(/VOICE_STT_BACKEND required/, err.message)
  end
end
