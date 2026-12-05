class OutfitRecommendationConversation < ApplicationRecord
  belongs_to :user

  has_and_belongs_to_many :wardrobe_items
end