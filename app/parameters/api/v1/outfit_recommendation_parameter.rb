
module Api
  module V1
    class OutfitRecommendationParameter
      def self.permitted_attributes
        [
          :occasion,
          :style,
          :preferences,
          :planned_for,
          :excluded_item_ids,
          {
            excluded_item_ids: [],
            location: %i[
              name
              latitude
              longitude
            ]
          }
        ]
      end
    end
  end
end
