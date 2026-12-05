module OutfitRecommendations
  class Service < ApplicationService
    def create(attributes)
      recommendation = Ai::Orchestration::OutfitRecommendation.new.call(
        user: current_user,
        request: attributes.to_h.symbolize_keys
      )

      enriched_recommendations = enrich_recommendation(recommendation)

      ActiveRecord::Base.transaction do
        persist_recommendations(enriched_recommendations, attributes)
      end

      success(
        enriched_recommendations,
        message: "Outfit recommendations generated successfully"
      )
    end

    private

    def persist_recommendations(recommendations, attributes)
      recommendations.each do |outfit|
        current_user.outfit_recommendation_conversations.create!(
          message: build_message(outfit),
          occasion: attributes[:occasion],
          wardrobe_items: outfit.items
        )
      end
    end

    def build_message(outfit)
      [
        outfit.title,
        outfit.reason,
        outfit.styling_tips
      ].compact.join("\n\n")
    end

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
          id: SecureRandom.uuid,
          title: outfit["title"],
          items: outfit["item_ids"].filter_map { |id| wardrobe_items[id] },
          reason: outfit["reason"],
          styling_tips: outfit["styling_tips"]
        )
      end
    end
  end
end