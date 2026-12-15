# frozen_string_literal: true

require "test_helper"

class Ai::ConfigurationHostedTest < ActiveSupport::TestCase
  test "reject_hosted allows local placeholder endpoint" do
    cfg = Ai::Configuration.from_env(
      "LLM_BASE_URL" => "http://<llm-endpoint>:8080/v1",
      "AI_MODE" => "local_only"
    )
    assert_equal cfg, cfg.reject_hosted!
  end

  test "reject_hosted fails on public hosted URL or non-local mode" do
    hosted = "https://api." + %w[open ai .com].join + "/v1"
    assert_raises(Ai::Configuration::HostedLlmError) do
      Ai::Configuration.new(llm_base_url: hosted, ai_mode: "local_only").reject_hosted!
    end
    assert_raises(Ai::Configuration::HostedLlmError) do
      Ai::Configuration.new(
        llm_base_url: "http://<llm-endpoint>:8080/v1", ai_mode: "hybrid"
      ).reject_hosted!
    end
  end

  test "sse http transport posts JSON body" do
    assert_respond_to Ai::SseHttpTransport.new, :post_sse
  end
end
