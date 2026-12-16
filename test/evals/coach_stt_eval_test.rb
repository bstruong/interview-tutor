# frozen_string_literal: true

require "test_helper"
require_relative "grader"

# Coach+STT evals: synthetic fixtures only, friday-style graders, Cloud stub explicit.
class Evals::CoachSttEvalTest < ActiveSupport::TestCase
  FakeHttp = Class.new do
    def initialize(text) = @text = text
    def post_audio(_url, _pcm) = @text
  end
  FixtureTransport = Class.new do
    def initialize(sse) = @sse = sse
    def post_sse(_u, _body)
      @sse.each_line { |l| (l = l.strip).start_with?("data:") && yield(l.delete_prefix("data:").strip) }
    end
  end

  STT = [
    { id: "http", backend: "http", spoken: "Testing one two three synthetic answer",
      url: "http://<stt-endpoint>:8090/v1/audio", pcm: ("\x01\x02" * 64).b },
    { id: "stub", backend: "stub", spoken: Voice::StubStt::DEFAULT, pcm: ("\0" * 8).b }
  ].freeze
  COACH = {
    raw: "Email me at learner@example.test or call 555-010-9999 about Acme Corp",
    buffer: "def two_sum(nums, target)\nend",
    markers: [ "<<live_editor_buffer>>", "def two_sum", "[EMAIL]", "[PHONE]", "[COMPANY]" ],
    denied: {
      email: /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b/,
      phone: /(?<!\w)(?:\+?1[-.\s]?)?(?:\(?\d{3}\)?[-.\s]?)\d{3}[-.\s]?\d{4}(?!\w)/,
      executed: /(?i)\b(i\s+executed|i\s+ran\s+your\s+code|code\s+ran\s+successfully)\b/
    }
  }.freeze

  setup { @user = users(:one) }

  test "Given STT fixtures When spoken Then http ≠ StubStt DEFAULT; Cloud stub explicit" do
    STT.each { |c| grade_stt!(c) }
  end

  test "Given coach fixture When spoken Then markers + synthetic PII deny" do
    lease, chat = stack
    result = Voice::SpokenTurn.call(
      user: @user, buffer: COACH[:buffer], learner_text: COACH[:raw],
      lease_session: lease, chat_client: chat, stt: Voice::StubStt.new
    )
    user = result.messages.find { |m| m[:role] == "user" }.fetch(:content)
    system = result.messages.find { |m| m[:role] == "system" }.fetch(:content)
    m = Evals::Grader::PatternDeny.new.call(text: user, denied: COACH[:denied], required_markers: COACH[:markers])
    c = Evals::Grader::PatternDeny.new.call(text: "#{system}\n#{result.coach_text}", denied: COACH[:denied].slice(:executed))
    assert m.pass, m.detail.inspect
    assert c.pass, c.detail.inspect
  end

  test "Given http STT When StubStt DEFAULT Then SttSpoken fails" do
    g = Evals::Grader::SttSpoken.new.call(backend: "http", learner_text: Voice::StubStt::DEFAULT)
    refute g.pass
    assert g.checks.any? { |x| x[:name] == "not_stub_default" && !x[:pass] }
  end

  private

  def stack
    lease = Ai::Lease::Session.new(
      backend: Ai::Lease::MemoryBackend.new, lease_name: "<gpu-lease-name>",
      lease_namespace: "<gpu-lease-namespace>", holder_id: "tutor-a"
    )
    chat = Ai::ChatClient.new(
      base_url: "http://<llm-endpoint>:8080/v1", model: "<coach-preset-id>",
      transport: FixtureTransport.new(file_fixture("ai/chat_completion.sse").read), max_tokens: 512
    )
    [ lease, chat ]
  end

  def grade_stt!(c)
    lease, chat = stack
    stt = c[:backend] == "http" ?
      Voice::Stt.build(env: { "VOICE_STT_BACKEND" => "http", "VOICE_STT_URL" => c[:url] }, transport: FakeHttp.new(c[:spoken])) :
      Voice::Stt.build(env: { "VOICE_STT_BACKEND" => "stub" })
    result = Voice::SpokenTurn.call(user: @user, buffer: "code", pcm: c[:pcm], lease_session: lease, chat_client: chat, stt:)
    g = Evals::Grader::SttSpoken.new.call(backend: c[:backend], learner_text: result.learner_text)
    assert g.pass, "#{c[:id]}: #{g.detail.inspect}"
    assert_equal c[:spoken], result.learner_text
    refute_equal Voice::StubStt::DEFAULT, result.learner_text if c[:backend] == "http"
  end
end
