# frozen_string_literal: true

require "test_helper"

class Voice::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(User.take) }

  test "show renders CodeMirror left and voice-only coach panel" do
    get voice_session_path
    assert_response :success
    assert_select "h1", text: /Two Sum/
    assert_select "[data-controller~=code-editor]", count: 1
    assert_select "[data-controller~=voice-mic]", count: 1
    assert_select "[data-voice-editor=buffer]", count: 1
    assert_select "[data-voice-coach-panel=true]", count: 1
    assert_select "[data-voice-mic=start]", count: 1
    assert_select "[data-voice-mic=start][data-action*='voice-mic#holdStart']", count: 1
    assert_select "[data-voice-mic-target=pcm].voice-pcm-input", count: 1
    assert_select "[data-voice-pcm=true][aria-hidden=true]", count: 1
    assert_select "[data-voice-transcript=readonly]", count: 1
    assert_select ".voice-workspace", count: 1
    assert_select ".voice-workspace__grid", count: 1
    assert_select ".voice-pane--editor", count: 1
    assert_select ".voice-pane--coach", count: 1
    assert_select ".voice-mic__disc", count: 1
    assert_select ".voice-editor__chrome", text: /Ruby/
    assert_select ".voice-workspace__mode", text: /Local-only/
    assert_select ".voice-coach__header h2", text: "F.R.I.D.A.Y."
    assert_no_match(/Kerry Condon|MCU/, response.body)
    # Propshaft :app expands to app/assets/**/*.css (includes voice_workspace).
    assert_match(/voice_workspace(-[a-f0-9]+)?\.css/, response.body)
    # Token colors ship as plain CSS (classHighlighter), not Tailwind JIT.
    css = Rails.root.join("app/assets/stylesheets/voice_workspace.css").read
    assert_match(/\.tok-keyword/, css)
    assert_match(/\.tok-string/, css)
    # Transcript code fences wrap; never overflow-x: auto/scroll.
    block = css[/\.voice-transcript__code\s*\{[^}]+\}/m]
    assert block, "expected .voice-transcript__code rule"
    assert_match(/white-space:\s*pre-wrap/, block)
    assert_match(/overflow-x:\s*hidden/, block)
    refute_match(/overflow-x:\s*(auto|scroll)/, block)
    assert_match(/\.voice-transcript__code\s+\.tok-keyword/, css)
    # Hard product constraint: no text chat composer in the coach panel.
    assert_select "[data-voice-coach-panel=true] textarea", count: 0
    assert_select "[data-voice-coach-panel=true] input[type=text]", count: 0
    assert_no_match(/Ask the coach|Send coach turn|name="message"/, response.body)
  end

  test "requires authentication" do
    sign_out
    get voice_session_path
    assert_redirected_to new_session_path
  end

  test "finish persists final buffer once on open session" do
    get voice_session_path
    ps = PracticeSession.where(user: User.take).order(:id).last
    post finish_voice_session_path, params: { buffer: "def done\nend" }
    assert_redirected_to root_path
    assert_equal "def done\nend", ps.reload.final_buffer
    assert ps.finished?
  end
end
