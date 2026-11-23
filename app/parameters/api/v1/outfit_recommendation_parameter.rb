module Api
  module V1
    class OutfitRecommendationParameter
      def self.permitted_attributes
        [
          :occasion,
          :style,
          :preferences,
          excluded_item_ids: []
        ]
      end
    end
  end
end