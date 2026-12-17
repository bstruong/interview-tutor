# frozen_string_literal: true

require "test_helper"

class Observability::GlitchtipTest < ActiveSupport::TestCase
  test "dsn gate and scrub" do
    assert_not Observability::Glitchtip.enabled?({})
    assert Observability::Glitchtip.enabled?({ "SENTRY_DSN" => "https://k@example/1" })
    out = Observability::Glitchtip.scrub_value(
      "learner_text" => "x", "note" => "/tmp/turn.webm", "safe" => "ok"
    )
    assert_equal "[filtered]", out["learner_text"]
    assert_includes out["note"], "[filtered]"
    assert_equal "ok", out["safe"]
    assert_includes Observability::Glitchtip.scrub_string("a@b.co"), "[EMAIL]"
  end
end
