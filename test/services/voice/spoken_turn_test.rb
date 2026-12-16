# frozen_string_literal: true

require "test_helper"

class Voice::SpokenTurnTest < ActiveSupport::TestCase
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    attr_reader :last_body
    def post_sse(_u, body)
      @last_body = body
      @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
    end
  end

  setup do
    @user = users(:one)
    @backend = Ai::Lease::MemoryBackend.new
    @lease = Ai::Lease::Session.new(
      backend: @backend, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "tutor-a"
    )
    @transport = FixtureTransport.new(file_fixture("ai/chat_completion.sse").read)
    @client = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport: @transport, max_tokens: 512
    )
  end

  test "buffer on turn, PII scrub, persist text, discard pcm" do
    pcm = ("\x00\x01" * 80).b
    result = Voice::SpokenTurn.call(
      user: @user, buffer: "def two_sum\nend", selection: "nums", cursor: "4",
      learner_text: "Call 555-010-9999 at Acme Corp", pcm:,
      lease_session: @lease, chat_client: @client, stt: Voice::StubStt.new
    )
    assert_equal :ok, result.status
    assert_includes result.learner_text, "[PHONE]"
    user = result.messages.find { |m| m[:role] == "user" }[:content]
    assert_includes user, "<<live_editor_buffer lines=1-based>>"
    assert_includes user, "1|def two_sum"
    assert_includes user, "<<cursor_line>>"
    assert_includes user, "[PHONE]"
    assert_equal 512, @transport.last_body[:max_tokens]
    assert result.attempt.persisted?
    refute PracticeAttempt.column_names.include?("pcm")
    refute result.attempt.attributes.value?(pcm)
    assert_equal :released, @lease.state
  end

  test "blank buffer fails closed; busy lease never steals" do
    stub = Voice::StubStt.new
    assert_raises(Voice::SpokenTurn::MissingBufferError) do
      Voice::SpokenTurn.call(user: @user, buffer: "  ", learner_text: "x",
                             lease_session: @lease, chat_client: @client, stt: stub)
    end
    Ai::Lease::Session.new(backend: @backend, lease_name: "<gpu-lease-name>",
                           lease_namespace: "<gpu-lease-namespace>", holder_id: "other").begin!
    result = Voice::SpokenTurn.call(user: @user, buffer: "code", learner_text: "help",
                                    lease_session: @lease, chat_client: @client, stt: stub)
    assert_equal :busy, result.status
    assert result.busy_signal.wait
    assert_nil @transport.last_body
  end
end
