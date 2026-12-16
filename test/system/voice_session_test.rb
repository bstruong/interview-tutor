# frozen_string_literal: true

require "application_system_test_case"
require_relative "../test_helpers/voice_system_helper"

class VoiceSessionTest < ApplicationSystemTestCase
  include VoiceSystemHelper

  setup { install_local_voice_stack!; sign_in_via_browser! }
  teardown { clear_local_voice_stack! }

  test "loads CodeMirror editor buffer hooks" do
    visit voice_session_path
    wait_for_codemirror!
    assert_selector "[data-controller~='code-editor']"
    assert_selector "[data-controller~='voice-mic']"
    assert_selector "[data-voice-editor='buffer']", visible: :all
    assert_selector "[data-voice-editor='selection']", visible: :all
    assert_selector "[data-voice-editor='cursor']", visible: :all
  end

  test "Ruby starter gets CodeMirror syntax highlight classes" do
    visit voice_session_path
    wait_for_codemirror!
    # classHighlighter + legacy ruby mode → .tok-keyword on def/end, etc.
    assert_selector ".voice-editor__host .tok-keyword", wait: 10
    assert_selector ".voice-editor__host .tok-comment", wait: 5
  end

  test "coach panel has no text chat composer" do
    visit voice_session_path
    wait_for_codemirror!
    within "[data-voice-coach-panel='true']" do
      assert_no_selector "textarea"
      assert_no_selector "input[type='text']"
      assert_no_text "Ask the coach"
      assert_no_text "Send coach turn"
      assert_selector "[data-voice-mic='start']"
      assert_selector "[data-voice-transcript='readonly']"
    end
    # pcm transfer input must stay off primary UX (no Browse… file control).
    assert_selector "input[data-voice-pcm='true'].voice-pcm-input", visible: :hidden
    assert_selector ".voice-workspace__grid"
    assert_selector ".voice-mic__disc"
    assert_text "Ruby"
  end

  test "speak turn with stubbed mic includes live editor buffer" do
    visit voice_session_path
    wait_for_codemirror!
    stub_browser_mic!
    live = "def two_sum(nums, target)\n  # e2e buffer\nend"
    set_live_editor_buffer!(live)
    speak_turn!
    assert_selector "[data-voice-line='coach']", text: /Lead with impact/, wait: 15
    assert_selector "[data-voice-coach-state='speaking']"
    assert_selector "[data-voice-tts-chunks]"
    assert_selector "[data-voice-tts-audio]", visible: :all
    user = @voice_transport.last_body[:messages].find { |m| m[:role] == "user" }[:content]
    assert_includes user, "<<live_editor_buffer lines=1-based>>"
    assert_includes user, "e2e buffer"
    assert_equal 512, @voice_transport.last_body[:max_tokens]
  end

  test "transcript keeps prior turns across Speak" do
    visit voice_session_path
    wait_for_codemirror!
    stub_browser_mic!
    set_live_editor_buffer!("def one\nend")
    speak_turn!
    assert_selector "[data-voice-line='coach']", count: 1, wait: 15
    Typing::LocalStack.test_double.lease_session.instance_variable_set(:@state, :idle)
    set_live_editor_buffer!("def two\nend")
    speak_turn!
    assert_selector "[data-voice-line='coach']", count: 2, wait: 15
    assert_selector "[data-voice-line='learner']", count: 2
  end

  test "busy lease shows fail-closed banner" do
    hold_foreign_gpu_lease!
    visit voice_session_path
    wait_for_codemirror!
    stub_browser_mic!
    set_live_editor_buffer!("def busy\nend")
    speak_turn!
    assert_selector "[data-busy-lease-kind]", wait: 15
    assert_text(/Lease unavailable|never steals|Wait|Lease busy/i)
    assert_nil @voice_transport.last_body
  end
end
