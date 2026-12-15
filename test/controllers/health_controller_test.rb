require "test_helper"

class HealthControllerTest < ActionDispatch::IntegrationTest
  test "health endpoint returns success" do
    get rails_health_check_path
    assert_response :success
  end
end
