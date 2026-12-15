# frozen_string_literal: true

require "test_helper"

class Typing::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(User.take) }

  test "show renders easy DSA fixture and CodeMirror buffer hooks" do
    get typing_session_path
    assert_response :success
    assert_select "h1", text: /Two Sum/
    assert_select "[data-controller=code-editor]", count: 1
    assert_select "[data-code-editor-target=host]", count: 1
    assert_select "input[data-typing-editor=buffer]", count: 1
    assert_select "input[data-typing-editor=selection]", count: 1
    assert_select "input[data-typing-editor=cursor]", count: 1
    assert_match(/def two_sum/, response.body)
  end

  test "requires authentication" do
    sign_out
    get typing_session_path
    assert_redirected_to new_session_path
  end
end
