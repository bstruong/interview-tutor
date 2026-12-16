# frozen_string_literal: true

require "test_helper"

class Ai::GenaiTracerTest < ActiveSupport::TestCase
  setup do
    @sink = Ai::GenaiTracer::MemorySink.new
    Ai::GenaiTracer.sink = @sink
    ENV["OTEL_GENAI_TRACING"] = "1"
  end

  teardown { ENV.delete("OTEL_GENAI_TRACING"); Ai::GenaiTracer.reset! }

  test "default off skips sink" do
    ENV.delete("OTEL_GENAI_TRACING")
    assert_equal "ok", Ai::GenaiTracer.trace(model: "m", messages: []) { "ok" }
    assert_empty @sink.spans
  end

  test "scrubs pii when enabled" do
    msgs = [ { role: "user", content: "email me a@b.co about Acme Corp" } ]
    assert_equal "coach", Ai::GenaiTracer.trace(model: "<coach-preset-id>", messages: msgs) { "coach" }
    body = @sink.spans.sole.attributes["gen_ai.input.messages"].sole["content"]
    assert_includes body, "[EMAIL]"
    assert_includes body, "[COMPANY]"
    assert_equal "coach", @sink.spans.sole.attributes["gen_ai.output"]
  end
end
