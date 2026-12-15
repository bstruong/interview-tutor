# frozen_string_literal: true

require "test_helper"

class Typing::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(User.take) }

  test "show renders easy DSA fixture and buffer field" do
    get typing_session_path
    assert_response :success
    assert_select "h1", text: /Two Sum/
    assert_select "textarea[data-typing-editor=buffer]", count: 1
    assert_match(/def two_sum/, response.body)
  end

  test "requires authentication" do
    sign_out
    get typing_session_path
    assert_redirected_to new_session_path
  end
end
