module ParameterConfigs
  module Api
    module V1
      class WardrobeItem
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
end