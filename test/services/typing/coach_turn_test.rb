# frozen_string_literal: true

require "test_helper"

class Typing::CoachTurnTest < ActiveSupport::TestCase
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    attr_reader :last_body
    def post_sse(_url, body)
      @last_body = body
      @sse.each_line do |line|
        line = line.strip
        next unless line.start_with?("data:")
        yield line.delete_prefix("data:").strip
      end
    end
  end

  setup do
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

  test "every turn includes live buffer and optional selection in LLM messages" do
    result = Typing::CoachTurn.call(
      buffer: "def two_sum(nums, target)\nend",
      selection: "nums",
      cursor: "12",
      message: "Is this O(n)?",
      lease_session: @lease,
      chat_client: @client
    )

    assert_equal :ok, result.status
    assert_equal "Lead with impact.", result.coach_text
    user = result.messages.find { |m| m[:role] == "user" }[:content]
    assert_includes user, "<<live_editor_buffer lines=1-based>>"
    assert_includes user, "1|def two_sum(nums, target)"
    assert_includes user, "<<selection>>"
    assert_includes user, "nums"
    assert_includes user, "<<cursor>>12"
    assert_includes user, "<<cursor_line>>"
    assert_equal 512, @transport.last_body[:max_tokens]
    assert_equal :released, @lease.state
  end

  test "blank buffer fails the bet closed" do
    assert_raises(Typing::CoachTurn::MissingBufferError) do
      Typing::CoachTurn.call(
        buffer: "  ", message: "help", lease_session: @lease, chat_client: @client
      )
    end
  end

  test "busy lease returns fail-closed signal without steal" do
    Ai::Lease::Session.new(
      backend: @backend, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "other"
    ).begin!

    result = Typing::CoachTurn.call(
      buffer: "code", message: "x", lease_session: @lease, chat_client: @client
    )
    assert_equal :busy, result.status
    assert result.busy_signal.wait
    assert_nil @transport.last_body
  end
end
