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
    ps = PracticeSession.where(user: User.take).order(:id).last
    assert_equal 2, ps.practice_attempts.count
    assert_nil ps.final_buffer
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

  test "empty coach content retries once then renders actionable flash" do
    empty = Class.new do
      def initialize = @calls = 0
      attr_reader :calls
      def post_sse(*)
        @calls += 1
        nil
      end
    end.new
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: Typing::LocalStack.test_double.config,
      lease_session: Typing::LocalStack.test_double.lease_session,
      chat_client: Ai::ChatClient.new(
        base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
        transport: empty, max_tokens: 1024
      )
    )
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "empty stream" }
    assert_response :unprocessable_entity
    assert_equal 2, empty.calls
    assert_match(/no visible content/, flash[:alert])
    assert_select "#alert", /no visible content/
  end

  test "EmptyContent recovers on automatic retry without flash" do
    good = file_fixture("ai/chat_completion.sse").read
    flaky = Class.new do
      def initialize(sse)
        @sse = sse
        @calls = 0
      end
      attr_reader :calls
      def post_sse(_u, _body)
        @calls += 1
        return if @calls == 1
        @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
      end
    end.new(good)
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: Typing::LocalStack.test_double.config,
      lease_session: Typing::LocalStack.test_double.lease_session,
      chat_client: Ai::ChatClient.new(
        base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
        transport: flaky, max_tokens: 1024
      )
    )
    post voice_spoken_turns_path, params: { buffer: "code", learner_text: "flaky empty then ok" }
    assert_response :success
    assert_equal 2, flaky.calls
    assert_nil flash[:alert]
    assert_match(/Lead with impact/, response.body)
  end

  # Gate #73: class-load NameError if bare Net:: is resolved under module Voice.
  test "UPSTREAM_NETWORK class-load resolves ::Net timeouts" do
    require "net/http"
    src = Rails.root.join("app/controllers/voice/spoken_turns_controller.rb").read
    assert_match(/require ["']net\/http["']/, src)
    assert_match(/::Net::OpenTimeout/, src)
    assert_match(/::Net::ReadTimeout/, src)
    refute_match(/(?<!:)Net::(?:Open|Read)Timeout/, src)

    consts = Voice::SpokenTurnsController::UPSTREAM_NETWORK
    assert_includes consts, ::Net::OpenTimeout
    assert_includes consts, ::Net::ReadTimeout
    consts.each { |klass| assert_kind_of Class, klass }
  end

  # Gate #74: coach text with Homelab SpeakNormalizer shapes must not 500 on TTS normalize.
  test "create normalizes Homelab inline and fence coach shapes through TTS" do
    use_sse_fixture!("ai/chat_completion_speak_shapes.sse")
    post voice_spoken_turns_path, params: { buffer: "def two_sum\nend", learner_text: "speak shapes" }
    assert_response :success
    # Display keeps inline backticks; fences render as highlighted pre (raw stays in DB).
    assert_match(/`nums`/, response.body)
    assert_select "pre.voice-transcript__code"
    assert_select "[data-voice-tts-chunks]"
    assert_select "[data-voice-tts-audio]"
    attempt = PracticeAttempt.where(user: User.take).order(:id).last
    assert_includes attempt.coach_text, "`nums`"
    assert_includes attempt.coach_text, "```ruby"
    # Stub TTS chunk text is speakable form — proves SpeakNormalizer ran without raising.
    spoken = Voice::KokoroTts.stub.synthesize(attempt.coach_text).map(&:text).join(" ")
    assert_includes spoken, "nums"
    assert_includes spoken, "oh of n"
    refute_match(/`/, spoken)
  end

  # Gate #72/#73: rescued upstream failures stay 422 + flash.now[:alert] (not opaque-only).
  test "rescued upstream failures render 422 with flash.now alert" do
    [
      [ ::Net::OpenTimeout, "execution expired" ],
      [ ::Net::ReadTimeout, "Net::ReadTimeout" ],
      [ Errno::ECONNREFUSED, "Connection refused - connect(2)" ]
    ].each do |error_class, message|
      Typing::LocalStack.test_double.lease_session.instance_variable_set(:@state, :idle)
      boom = Class.new do
        define_method(:post_sse) { |*| raise error_class, message }
      end.new
      Typing::LocalStack.test_double = Typing::LocalStack.new(
        config: Typing::LocalStack.test_double.config,
        lease_session: Typing::LocalStack.test_double.lease_session,
        chat_client: Ai::ChatClient.new(
          base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
          transport: boom, max_tokens: 512
        )
      )
      post voice_spoken_turns_path, params: { buffer: "code", learner_text: "upstream #{error_class}" }
      assert_response :unprocessable_entity, "expected 422 for #{error_class}"
      assert_match(/Voice upstream unreachable/, flash[:alert])
      assert_match(/<stt-endpoint>/, flash[:alert])
      assert_match(/<llm-endpoint>/, flash[:alert])
      # flash.now → alert is in this response body (mic fetch can swap it).
      assert_select "#alert.voice-workspace__flash--alert", /Voice upstream unreachable/
      refute_match(/Spoken turn failed/, response.body)
    end
  end

  private

  def use_sse_fixture!(relative)
    transport = Class.new do
      def initialize(sse) = @sse = sse
      attr_reader :last_body
      def post_sse(_u, body)
        @last_body = body
        @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
      end
    end.new(file_fixture(relative).read)
    cfg = Typing::LocalStack.test_double.config
    lease = Typing::LocalStack.test_double.lease_session
    Typing::LocalStack.test_double = Typing::LocalStack.new(
      config: cfg, lease_session: lease,
      chat_client: Ai::ChatClient.new(
        base_url: cfg.llm_base_url, model: cfg.llm_model, transport:, max_tokens: 512
      )
    )
    @transport = transport
  end
end
