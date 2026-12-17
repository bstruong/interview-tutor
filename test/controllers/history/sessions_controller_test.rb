# frozen_string_literal: true

require "test_helper"

class History::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(User.take) }

  test "index lists sessions; show is read-only transcript with final buffer" do
    ps = Practice::VoiceSession.start(user: User.take, problem: Typing::ProblemFixture.default)
    Practice::RecordAttempt.call(
      user: User.take, learner_text: "first speak", coach_text: "coach reply", practice_session: ps
    )
    Practice::VoiceSession.finish(session: ps, buffer: "def two_sum\nend")

    get history_path
    assert_response :success
    assert_select "[data-history=row]", text: /Two Sum/
    assert_select "textarea", count: 0

    get history_session_path(ps)
    assert_response :success
    assert_select "[data-voice-line=learner]", text: /first speak/
    assert_select "[data-voice-line=coach]", text: /coach reply/
    assert_select "[data-history=final-buffer]", text: /def two_sum/
    assert_select "textarea", count: 0
    assert_no_match(/name="message"/, response.body)
  end

  test "requires authentication" do
    sign_out
    get history_path
    assert_redirected_to new_session_path
  end
end
