require "test_helper"

class EstimatesControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get estimates_show_url
    assert_response :success
  end

  test "should get pdf" do
    get estimates_pdf_url
    assert_response :success
  end
end
