# frozen_string_literal: true

require "test_helper"

class Ai::ChatTurnTest < ActiveSupport::TestCase
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    def post_sse(*)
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
  end

  test "configuration require_llm and from_env" do
    cfg = Ai::Configuration.from_env(
      "LLM_BASE_URL" => "http://<llm-endpoint>:8080/v1",
      "GPU_LEASE_NAME" => "<gpu-lease-name>",
      "GPU_LEASE_NAMESPACE" => "<gpu-lease-namespace>",
      "GPU_LEASE_HOLDER_ID" => "tutor-a"
    )
    assert_equal "Lead with impact.", Ai::ChatClient.from_configuration(cfg, transport: @transport).stream_chat(messages: [])
    assert_raises(Ai::Lease::ConfigurationError) { Ai::Configuration.new.require_llm! }
  end
end
