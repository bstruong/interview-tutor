# frozen_string_literal: true

require "test_helper"

class Ai::ChatTurnTest < ActiveSupport::TestCase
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
    @lease = Ai::Lease::Session.new(
      backend: Ai::Lease::MemoryBackend.new, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "tutor-a"
    )
    @transport = FixtureTransport.new(file_fixture("ai/chat_completion.sse").read)
    @client = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>", transport: @transport
    )
  end

  test "begin stream end wires stub coach tokens" do
    turn = Ai::ChatTurn.new(lease_session: @lease, chat_client: @client)
    assert_equal "Lead with impact.", turn.run!(messages: [ { role: "user", content: "x" } ])
    assert_equal %i[began heartbeat streamed ended], turn.events
    assert_equal :released, @lease.state
    assert_equal 1024, @transport.last_body[:max_tokens]
  end

  test "run succeeds when release finds lease already missing" do
    backend = Class.new {
      def acquire(**) = :acquired
      def heartbeat(**) = :ok
      def release(**) = :missing
    }.new
    lease = Ai::Lease::Session.new(
      backend:, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "tutor-a"
    )
    turn = Ai::ChatTurn.new(lease_session: lease, chat_client: @client)
    assert_equal "Lead with impact.", turn.run!(messages: [ { role: "user", content: "x" } ])
    assert_equal %i[began heartbeat streamed ended], turn.events
    assert_equal :released, lease.state
  end

  test "ignores reasoning_content and keeps visible content" do
    transport = FixtureTransport.new(file_fixture("ai/chat_completion_reasoning.sse").read)
    client = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport:, max_tokens: 512
    )
    assert_equal "Lead with impact.", client.stream_chat(messages: [])
  end

  test "empty visible content fails closed after one retry" do
    transport = Class.new do
      def initialize(sse)
        @sse = sse
        @calls = 0
      end
      attr_reader :calls
      def post_sse(*)
        @calls += 1
        @sse.each_line do |line|
          line = line.strip
          next unless line.start_with?("data:")
          yield line.delete_prefix("data:").strip
        end
      end
    end.new(file_fixture("ai/chat_completion_reasoning_only.sse").read)
    client = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport:, max_tokens: 64
    )
    assert_raises(Ai::ChatClient::EmptyContentError) { client.stream_chat(messages: []) }
    assert_equal 2, transport.calls
  end

  test "EmptyContent retries once then returns visible content" do
    good = file_fixture("ai/chat_completion.sse").read
    transport = Class.new do
      def initialize(good)
        @good = good
        @calls = 0
      end
      attr_reader :calls
      def post_sse(_url, _body)
        @calls += 1
        return if @calls == 1 # empty first stream
        @good.each_line do |line|
          line = line.strip
          next unless line.start_with?("data:")
          yield line.delete_prefix("data:").strip
        end
      end
    end.new(good)
    client = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport:, max_tokens: 1024
    )
    assert_equal "Lead with impact.", client.stream_chat(messages: [])
    assert_equal 2, transport.calls
  end

  test "configuration require_llm and from_env defaults max_tokens" do
    cfg = Ai::Configuration.from_env(
      "LLM_BASE_URL" => "http://<llm-endpoint>:8080/v1",
      "GPU_LEASE_NAME" => "<gpu-lease-name>",
      "GPU_LEASE_NAMESPACE" => "<gpu-lease-namespace>",
      "GPU_LEASE_HOLDER_ID" => "tutor-a"
    )
    assert_equal 1024, cfg.llm_max_tokens
    assert_equal "Lead with impact.", Ai::ChatClient.from_configuration(cfg, transport: @transport).stream_chat(messages: [])
    assert_raises(Ai::Lease::ConfigurationError) { Ai::Configuration.new.require_llm! }
    assert_equal cfg, cfg.require_lease!
  end
end
