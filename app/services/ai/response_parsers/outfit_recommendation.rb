module Ai
  module ResponseParsers
    class OutfitRecommendation
      class InvalidResponse < StandardError; end

      def call(response, wardrobe_items:)
        allowed_item_ids = wardrobe_items.map { |item| item[:id] }
        result = JSON.parse(response.fetch(:text))
        outfits = result.fetch("outfits")

        raise InvalidResponse, "Too many outfits" if outfits.size > 3

        outfits.each do |outfit|
          item_ids = outfit.fetch("item_ids")

          raise InvalidResponse, "Outfit has no items" if item_ids.empty?

          unless item_ids.uniq == item_ids
            raise InvalidResponse, "Duplicate wardrobe item IDs"
          end

          unless (item_ids - allowed_item_ids).empty?
            raise InvalidResponse, "Unknown wardrobe item IDs"
          end

          validate_categories!(item_ids, wardrobe_items)
        end

        result
      rescue JSON::ParserError, KeyError, TypeError => e
        raise InvalidResponse, "Invalid recommendation response: #{e.message}"
      end

      private

      def validate_categories!(item_ids, wardrobe_items)
        selected_items = wardrobe_items.select do |item|
          item_ids.include?(item[:id])
        end

        categories = selected_items.map { |item| item[:category] }

        return if categories.uniq.size == categories.size

        raise InvalidResponse,
          "An outfit cannot contain multiple items from the same category"
      end
    end
  end
end