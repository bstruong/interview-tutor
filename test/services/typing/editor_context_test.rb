# frozen_string_literal: true

require "test_helper"

class Typing::EditorContextTest < ActiveSupport::TestCase
  test "numbers buffer lines 1-based and derives cursor_line" do
    buffer = "def two_sum\n  nums\nend"
    block = Typing::EditorContext.block(buffer:, selection: "nums", cursor: "14")

    assert_includes block, "<<live_editor_buffer lines=1-based>>"
    assert_includes block, "1|def two_sum"
    assert_includes block, "2|  nums"
    assert_includes block, "3|end"
    assert_includes block, "<<selection>>\nnums\n<</selection>>"
    assert_includes block, "<<cursor>>14<</cursor>>"
    assert_includes block, "<<cursor_line>>2<</cursor_line>>"
    assert_equal 2, Typing::EditorContext.cursor_line(buffer, 14)
  end
end
