# frozen_string_literal: true

require "test_helper"

class Typing::CoachTurnsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as(User.take)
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

  teardown { Typing::LocalStack.test_double = nil }

  test "create includes live buffer on coach turn" do
    post typing_coach_turns_path, params: { buffer: "def two_sum\nend", selection: "nums", message: "hint?" }
    assert_response :success
    assert_match(/Lead with impact/, response.body)
    user = @transport.last_body[:messages].find { |m| m[:role] == "user" }[:content]
    assert_includes user, "<<live_editor_buffer>>"
    assert_equal 512, @transport.last_body[:max_tokens]
  end

  test "busy lease renders fail-closed banner" do
    Ai::Lease::Session.new(backend: @backend, lease_name: "<gpu-lease-name>",
                           lease_namespace: "<gpu-lease-namespace>", holder_id: "other").begin!
    post typing_coach_turns_path, params: { buffer: "code", message: "x" }
    assert_response :service_unavailable
    assert_select "[data-busy-lease-kind]"
  end
end
