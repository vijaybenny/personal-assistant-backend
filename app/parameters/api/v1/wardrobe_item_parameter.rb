module Api
  module V1
    class WardrobeItemParameter
      def self.permitted_attributes
        [
          :name,
          :category,
          :subcategory,
          :brand,
          :color,
          :description,
          :image
        ]
      end
    end
  end
end