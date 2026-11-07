require "test_helper"

class WardrobeItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @wardrobe_item = wardrobe_items(:one)
  end

  test "should get index" do
    get wardrobe_items_url, as: :json
    assert_response :success
  end

  test "should create wardrobe_item" do
    assert_difference("WardrobeItem.count") do
      post wardrobe_items_url, params: { wardrobe_item: { item_type: @wardrobe_item.item_type } }, as: :json
    end

    assert_response :created
  end

  test "should show wardrobe_item" do
    get wardrobe_item_url(@wardrobe_item), as: :json
    assert_response :success
  end

  test "should update wardrobe_item" do
    patch wardrobe_item_url(@wardrobe_item), params: { wardrobe_item: { item_type: @wardrobe_item.item_type } }, as: :json
    assert_response :success
  end

  test "should destroy wardrobe_item" do
    assert_difference("WardrobeItem.count", -1) do
      delete wardrobe_item_url(@wardrobe_item), as: :json
    end

    assert_response :no_content
  end
end
