require "test_helper"

class EstimateTemplatesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get estimate_templates_index_url
    assert_response :success
  end

  test "should get show" do
    get estimate_templates_show_url
    assert_response :success
  end

  test "should get new" do
    get estimate_templates_new_url
    assert_response :success
  end

  test "should get create" do
    get estimate_templates_create_url
    assert_response :success
  end
end
