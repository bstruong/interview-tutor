# frozen_string_literal: true

require "test_helper"

class Voice::TranscriptMarkupTest < ActiveSupport::TestCase
  test "fenced ruby becomes tok-highlighted pre; prose escapes HTML" do
    html = Voice::TranscriptMarkup.call("Try:\n```ruby\ndef hi\n  # c\nend\n```\nDone <ok>.")
    assert_includes html, 'class="voice-transcript__code"'
    assert_includes html, 'data-lang="ruby"'
    assert_includes html, "tok-keyword"
    assert_includes html, "tok-comment"
    assert_includes html, "Done &lt;ok&gt;."
    refute_includes html, "```"
    assert_equal "Lead with impact.", Voice::TranscriptMarkup.call("Lead with impact.")
  end
end
