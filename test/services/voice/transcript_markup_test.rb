# frozen_string_literal: true

require "test_helper"

class Voice::TranscriptMarkupTest < ActiveSupport::TestCase
  # Homelab-shaped fixtures: jammed openers/closers, mid-line fences, mixed prose.
  CASES = [
    {
      name: "proper ruby fence with newline",
      input: "Try:\n```ruby\ndef hi\n  # c\nend\n```\nDone <ok>.",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_escape: "Done &lt;ok&gt;.",
      refute_fence: true
    },
    {
      name: "jammed rubydef (no newline after lang)",
      input: "Prefer:\n```rubydef two_sum(nums, target)\n  seen = {}\nend\n```\nnext.",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "two_sum",
      refute_fence: true
    },
    {
      name: "jammed rb opener",
      input: "```rbdef hello\nend\n```",
      expect_code: true,
      expect_tok: true,
      expect_lang: "rb",
      expect_snippet: "hello",
      refute_fence: true
    },
    {
      name: "closing fence and trailing prose",
      input: "Lead:\n```ruby\nx = 1\n```\nThen explain.",
      expect_code: true,
      expect_tok: false,
      expect_lang: "ruby",
      expect_escape: "Then explain.",
      expect_snippet: "tok-number",
      refute_fence: true
    },
    {
      name: "mixed prose without fences",
      input: "Lead with impact.",
      expect_code: false,
      expect_exact: "Lead with impact."
    },
    {
      name: "uppercase RUBY jam still highlights",
      input: "```RUBYdef foo\nend\n```",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "foo",
      refute_fence: true
    },
    # Homelab FAIL after #70: opener normalize alone was not enough.
    {
      name: "Homelab FAIL: jammed closer end```",
      input: "```rubydef two_sum(nums, target)\n  seen = {}\nend```",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "two_sum",
      refute_fence: true
    },
    {
      name: "Homelab FAIL: mid-line jammed opener",
      input: "Prefer: ```rubydef two_sum(nums, target)\n  seen = {}\nend\n```\nnext.",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "two_sum",
      refute_fence: true
    },
    {
      name: "Homelab FAIL: mid-line jam + glued closer + trailing prose",
      input: "Try: ```rubydef two_sum(nums, target)\n  seen = {}\nend``` done",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "two_sum",
      expect_escape: "done",
      refute_fence: true
    },
    {
      name: "indented fence lines still highlight",
      input: "  ```ruby\ndef hi\nend\n  ```",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "hi",
      refute_fence: true
    },
    {
      name: "unclosed jammed opener closes at end",
      input: "```rubydef two_sum(nums, target)\n  seen = {}\nend",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "two_sum",
      refute_fence: true
    },
    {
      name: "space after ticks before lang",
      input: "``` ruby\ndef hi\nend\n```",
      expect_code: true,
      expect_tok: true,
      expect_lang: "ruby",
      expect_snippet: "hi",
      refute_fence: true
    }
  ].freeze

  CASES.each do |c|
    test c[:name] do
      html = Voice::TranscriptMarkup.call(c[:input])

      if c[:expect_exact]
        assert_equal c[:expect_exact], html
        next
      end

      if c[:expect_code]
        assert_includes html, 'class="voice-transcript__code"'
        assert_includes html, %(data-lang="#{c[:expect_lang]}")
      else
        refute_includes html, "voice-transcript__code"
      end

      assert_includes html, "tok-keyword" if c[:expect_tok]
      assert_includes html, c[:expect_snippet] if c[:expect_snippet]
      assert_includes html, c[:expect_escape] if c[:expect_escape]
      refute_includes html, "```" if c[:refute_fence]
    end
  end

  test "helper path emits pre.voice-transcript__code for Homelab FAIL shape" do
    html = ApplicationController.helpers.voice_coach_transcript(
      "Try: ```rubydef two_sum(nums, target)\n  seen = {}\nend``` done"
    )
    assert_kind_of ActiveSupport::SafeBuffer, html
    assert_includes html, '<pre class="voice-transcript__code"'
    assert_includes html, "tok-keyword"
    refute_includes html, "```"
  end
end
