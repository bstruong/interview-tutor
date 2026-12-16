# frozen_string_literal: true

require "test_helper"

class Voice::SpokenTurnsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as(User.take)
    ENV["VOICE_STT_BACKEND"] = "stub"
    ENV["VOICE_TTS_BACKEND"] = "stub"
    backend = Ai::Lease::MemoryBackend.new
    @transport = Class.new do
      def initialize(sse) = @sse = sse
      attr_reader :last_body
      def post_sse(_u, body)
        @last_body = body
        @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
      end
    end.new(file_fixture("ai/chat_completion.sse").read)
    cfg = Ai::Configuration.new(
      llm_base_url: "http://<llm-endpoint>:8080/v1", llm_model: "<coach-preset-id>", llm_max_tokens: 512,
      gpu_lease_name: "<gpu-lease-name>", gpu_lease_namespace: "<gpu-lease-namespace>",
      holder_id: "tutor-a", ai_mode: "local_only"
    )
    lease = Ai::Lease::Session.new(backend:, lease_name: cfg.gpu_lease_name,
                                   lease_namespace: cfg.gpu_lease_namespace, holder_id: cfg.holder_id)
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: cfg, lease_session: lease,
      chat_client: Ai::ChatClient.new(base_url: cfg.llm_base_url, model: cfg.llm_model,
                                      transport: @transport, max_tokens: 512)
    )
    @backend = backend
  end

  teardown do
    Typing::LocalStack.test_double = nil
    ENV.delete("VOICE_STT_BACKEND")
    ENV.delete("VOICE_TTS_BACKEND")
  end

  test "create speaks turn with live buffer and no text composer" do
    post voice_spoken_turns_path, params: { buffer: "def two_sum\nend", selection: "nums",
                                            learner_text: "explicit stub path" }
    assert_response :success
    assert_match(/Lead with impact/, response.body)
    assert_select "[data-voice-coach-panel=true] textarea", count: 0
    assert_select "[data-voice-coach-state=speaking]"
    assert_select "[data-voice-tts-chunks]"
    assert_select "[data-voice-tts-audio]"
    assert_select "[data-voice-tts-slot]"
    assert_select ".voice-pane--coach"
    user = @transport.last_body[:messages].find { |m| m[:role] == "user" }[:content]
    assert_includes user, "<<live_editor_buffer>>"
    assert_equal 512, @transport.last_body[:max_tokens]
    assert_equal 1, PracticeAttempt.where(user: User.take).count
  end

  test "transcript accumulates across spoken turns in one session" do
    get voice_session_path
    post voice_spoken_turns_path, params: { buffer: "def a\nend", learner_text: "first turn phrase" }
    assert_response :success
    # test_double reuses one Session; product build() mints idle per request.
    Typing::LocalStack.test_double.lease_session.instance_variable_set(:@state, :idle)
    post voice_spoken_turns_path, params: { buffer: "def b\nend", learner_text: "second turn phrase" }
    assert_response :success
    assert_select "[data-voice-line=learner]", count: 2
    assert_select "[data-voice-line=coach]", count: 2
    assert_match(/first turn phrase/, response.body)
    assert_match(/second turn phrase/, response.body)
    assert_equal 2, PracticeAttempt.where(user: User.take).count
  end

  test "create accepts uploaded pcm audio blob on explicit stub backend" do
    Tempfile.create([ "turn", ".webm" ]) do |file|
      file.binmode
      file.write("\0\1\2\3".b)
      file.rewind
      pcm = Rack::Test::UploadedFile.new(file.path, "audio/webm")
      post voice_spoken_turns_path, params: { buffer: "def two_sum\nend", pcm: }
    end
    assert_response :success
    assert_match(/Lead with impact/, response.body)
    assert_equal 1, PracticeAttempt.where(user: User.take).count
  end

  test "busy lease renders fail-closed banner" do
    Ai::Lease::Session.new(backend: @backend, lease_name: "<gpu-lease-name>",
                           lease_namespace: "<gpu-lease-namespace>", holder_id: "other").begin!
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "busy check" }
    assert_response :service_unavailable
    assert_select "[data-busy-lease-kind]"
  end

  test "missing VOICE_STT_BACKEND fails closed loudly" do
    ENV.delete("VOICE_STT_BACKEND")
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "x" }
    assert_response :unprocessable_entity
    assert_match(/VOICE_STT_BACKEND required/, flash[:alert])
    assert_select "#alert", /VOICE_STT_BACKEND required/
  end

  test "empty coach content renders actionable flash for mic fetch" do
    empty = Class.new do
      def post_sse(*) = nil
    end.new
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: Typing::LocalStack.test_double.config,
      lease_session: Typing::LocalStack.test_double.lease_session,
      chat_client: Ai::ChatClient.new(
        base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
        transport: empty, max_tokens: 512
      )
    )
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "empty stream" }
    assert_response :unprocessable_entity
    assert_match(/no visible content/, flash[:alert])
    assert_select "#alert", /no visible content/
  end

  test "UPSTREAM_NETWORK uses top-level Net timeouts" do
    require "net/http"
    assert_includes Voice::SpokenTurnsController::UPSTREAM_NETWORK, ::Net::OpenTimeout
    assert_includes Voice::SpokenTurnsController::UPSTREAM_NETWORK, ::Net::ReadTimeout
  end

  test "OpenTimeout rescue renders 422 flash without hostname" do
    boom = Class.new do
      def post_sse(*) = raise ::Net::OpenTimeout, "execution expired"
    end.new
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: Typing::LocalStack.test_double.config,
      lease_session: Typing::LocalStack.test_double.lease_session,
      chat_client: Ai::ChatClient.new(
        base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
        transport: boom, max_tokens: 512
      )
    )
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "timeout path" }
    assert_response :unprocessable_entity
    assert_match(/Voice upstream unreachable/, flash[:alert])
    assert_match(/<stt-endpoint>/, flash[:alert])
    assert_match(/<llm-endpoint>/, flash[:alert])
    assert_select "#alert", /Voice upstream unreachable/
  end
end
