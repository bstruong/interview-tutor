# frozen_string_literal: true

require "test_helper"

class Voice::PiiScrubTest < ActiveSupport::TestCase
  test "scrubs email phone company url" do
    result = Voice::PiiScrub.call("email me a@b.co or 555-010-9999 at Acme Corp https://example.com/x")
    assert_includes result.text, "[EMAIL]"
    assert_includes result.text, "[PHONE]"
    assert_includes result.text, "[COMPANY]"
    assert_includes result.text, "[URL]"
    assert_includes result.kinds, :email
    assert_includes result.kinds, :phone
    assert_includes result.kinds, :company
    assert_includes result.kinds, :url
  end
end
