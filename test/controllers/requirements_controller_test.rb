require "test_helper"

class RequirementsControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get requirements_create_url
    assert_response :success
  end

  test "should get show" do
    get requirements_show_url
    assert_response :success
  end
end
