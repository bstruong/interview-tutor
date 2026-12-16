# frozen_string_literal: true

require "test_helper"

class Voice::TranscriptMarkupTest < ActiveSupport::TestCase
  # Homelab-shaped fixtures: jammed openers, proper fences, mixed prose.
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
end
