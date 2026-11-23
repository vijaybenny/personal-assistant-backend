
require "rails_helper"

RSpec.describe Ai::Context::WardrobeBuilder do
  subject(:builder) { described_class.new }

  let(:user) { create(:user) }

  describe "#call" do
    context "when wardrobe items have images" do
      let!(:item_with_image) do
        create(
          :wardrobe_item,
          user: user,
          category: "shirt",
          color: "Blue",
          image: fixture_file_upload(
            Rails.root.join("spec/fixtures/files/wardrobe-shirt.jpg"),
            "image/jpeg"
          )
        )
      end

      it "includes wardrobe attributes and image data" do
        result = builder.call(user: user)

        expect(result[:wardrobe_items]).to contain_exactly(
          hash_including(
            id: item_with_image.id,
            category: "shirt",
            color: "Blue",
            has_image: true
          )
        )

        expect(result[:images].size).to eq(1)

        image = result[:images].first

        expect(image[:item_id]).to eq(item_with_image.id)
        expect(image[:mime_type]).to eq("image/jpeg")
        expect(image[:data]).to be_a(String)
        expect(image[:data]).not_to be_empty
      end
    end

    context "when wardrobe items do not have images" do
      let!(:item_without_image) do
        create(
          :wardrobe_item,
          user: user,
          category: "trousers",
          color: "Black"
        )
      end

      it "includes the item without creating image data" do
        result = builder.call(user: user)

        expect(result[:wardrobe_items]).to contain_exactly(
          hash_including(
            id: item_without_image.id,
            has_image: false
          )
        )

        expect(result[:images]).to be_empty
      end
    end

    context "when excluding wardrobe items" do
      let!(:included_item) do
        create(:wardrobe_item, user: user, category: "shirt", color: "Blue")
      end

      let!(:excluded_item) do
        create(:wardrobe_item, user: user, category: "trousers", color: "Black")
      end

      it "excludes the item from both attributes and images" do
        result = builder.call(
          user: user,
          excluded_item_ids: [excluded_item.id]
        )

        returned_ids = result[:wardrobe_items].map { |item| item[:id] }

        expect(returned_ids).to contain_exactly(included_item.id)
        expect(returned_ids).not_to include(excluded_item.id)
      end
    end

    context "when another user owns wardrobe items" do
      let(:another_user) { create(:user, :another_user) }

      let!(:another_users_item) do
        create(
          :wardrobe_item,
          user: another_user,
          category: "shirt",
          color: "Red"
        )
      end

      it "does not include another user's wardrobe items" do
        result = builder.call(user: user)

        returned_ids = result[:wardrobe_items].map { |item| item[:id] }

        expect(returned_ids).not_to include(another_users_item.id)
      end
    end
  end
end
