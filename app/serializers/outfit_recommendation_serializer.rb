
class OutfitRecommendationSerializer < ApplicationSerializer
  include FastJsonapi::ObjectSerializer

  set_id proc { SecureRandom.uuid }

  attributes :id, :title, :reason, :styling_tips

  attribute :items do |outfit|
    outfit[:items].map do |item|
      WardrobeItemSerializer.new(item).serializable_hash
    end
  end
end