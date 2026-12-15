# frozen_string_literal: true

require "test_helper"

class Practice::RecordAttemptTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
  end

  test "persists learner and coach text" do
    attempt = Practice::RecordAttempt.call(
      user: @user,
      learner_text: "I owned the launch outcome.",
      coach_text: "Lead with impact."
    )
    assert attempt.persisted?
    assert_equal "I owned the launch outcome.", attempt.learner_text
    assert_equal "Lead with impact.", attempt.coach_text
    assert_equal @user.id, attempt.user_id
  end

  test "discards pcm and never stores audio columns" do
    pcm = ("\x00\x01" * 160).b
    attempt = Practice::RecordAttempt.call(
      user: @user,
      learner_text: "scrubbed transcript",
      coach_text: "ok",
      pcm:
    )
    assert attempt.persisted?
    refute PracticeAttempt.column_names.include?("pcm")
    refute PracticeAttempt.column_names.include?("audio")
    refute attempt.attributes.value?(pcm)
  end
end
