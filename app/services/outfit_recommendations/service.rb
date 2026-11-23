module OutfitRecommendations
  class Service < ApplicationService
    def create(attributes)
      recommendation = Ai::Orchestration::OutfitRecommendation.new.call(
        user: current_user,
        request: attributes.to_h.symbolize_keys
      )

      success(
        enrich_recommendation(recommendation),
        message: "Outfit recommendations generated successfully"
      )
    end

    private
    
    def enrich_recommendation(recommendation)
      item_ids = recommendation["outfits"].flat_map do |outfit|
        outfit["item_ids"]
      end.uniq

      wardrobe_items = current_user.wardrobe_items
        .includes(image_attachment: :blob)
        .where(id: item_ids)
        .index_by(&:id)

      recommendation["outfits"].map do |outfit|
        OpenStruct.new(
          title: outfit["title"],
          items: outfit["item_ids"].filter_map { |id| wardrobe_items[id] },
          reason: outfit["reason"],
          styling_tips: outfit["styling_tips"]
        )
      end
    end
  end
end