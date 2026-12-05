class OutfitRecommendationConversationSerializer < ApplicationSerializer
  attributes :id,
             :message,
             :occasion,
             :created_at

  attribute :wardrobe_items do |conversation|
    conversation.wardrobe_items.map do |item|
      WardrobeItemSerializer.new(item).serializable_hash
    end
  end
end