
require "rails_helper"

RSpec.describe Ai::ResponseParsers::OutfitRecommendation do
  subject(:parser) { described_class.new }

  let(:wardrobe_items) do
    [
      { id: 1, category: "shirt" },
      { id: 2, category: "trousers" },
      { id: 3, category: "shoes" },
      { id: 4, category: "shirt" }
    ]
  end

  def response(outfits)
    { text: { outfits: outfits }.to_json }
  end

  def outfit(item_ids)
    {
      title: "Smart casual",
      item_ids: item_ids,
      reason: "A coordinated outfit",
      styling_tips: ["Keep the look simple"]
    }
  end

  describe "#call" do
    it "accepts a valid outfit" do
      result = parser.call(
        response([outfit([1, 2, 3])]),
        wardrobe_items: wardrobe_items
      )

      expect(result["outfits"].size).to eq(1)
    end

    it "accepts an empty recommendation list" do
      result = parser.call(
        response([]),
        wardrobe_items: wardrobe_items
      )

      expect(result["outfits"]).to be_empty
    end

    it "rejects unknown wardrobe item IDs" do
      expect {
        parser.call(
          response([outfit([1, 99])]),
          wardrobe_items: wardrobe_items
        )
      }.to raise_error(described_class::InvalidResponse)
    end

    it "rejects duplicate item IDs" do
      expect {
        parser.call(
          response([outfit([1, 1])]),
          wardrobe_items: wardrobe_items
        )
      }.to raise_error(described_class::InvalidResponse)
    end

    it "rejects multiple items from the same category" do
      expect {
        parser.call(
          response([outfit([1, 4])]),
          wardrobe_items: wardrobe_items
        )
      }.to raise_error(described_class::InvalidResponse)
    end

    it "rejects more than three outfits" do
      expect {
        parser.call(
          response([
            outfit([1, 2]),
            outfit([1, 3]),
            outfit([2, 3]),
            outfit([1, 2, 3])
          ]),
          wardrobe_items: wardrobe_items
        )
      }.to raise_error(described_class::InvalidResponse)
    end
  end
end
