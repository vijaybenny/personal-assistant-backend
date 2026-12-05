
module Ai
  module ResponseParsers
    class OutfitRecommendation
      class InvalidResponse < StandardError; end

      CATEGORY_GROUPS = [
        %w[shirt tshirt],
        %w[shoes sandals],
        %w[pant],
        %w[perfume]
      ].freeze

      def call(response, wardrobe_items:)
        allowed_item_ids = wardrobe_items.map { |item| item[:id] }
        items_by_id = wardrobe_items.index_by { |item| item[:id] }

        result = JSON.parse(response.fetch(:text))
        outfits = result.fetch("outfits")

        raise InvalidResponse, "Too many outfits" if outfits.size > 3

        outfits.each do |outfit|
          item_ids = outfit.fetch("item_ids")
          fragrance_item_ids = outfit.fetch("fragrance_item_ids")
          fragrance_reason = outfit.fetch("fragrance_reason")

          raise InvalidResponse, "Outfit has no items" if item_ids.empty?

          unless item_ids.uniq == item_ids
            raise InvalidResponse, "Duplicate wardrobe item IDs"
          end

          unless (item_ids - allowed_item_ids).empty?
            raise InvalidResponse, "Unknown wardrobe item IDs"
          end

          validate_categories!(item_ids, items_by_id)
          validate_fragrance!(
            item_ids,
            fragrance_item_ids,
            fragrance_reason,
            items_by_id
          )
        end

        result
      rescue JSON::ParserError, KeyError, TypeError => e
        raise InvalidResponse, "Invalid recommendation response: #{e.message}"
      end

      private

      def validate_categories!(item_ids, items_by_id)
        selected_items = item_ids.map { |id| items_by_id.fetch(id) }
        categories = selected_items.map { |item| item[:category] }

        CATEGORY_GROUPS.each do |category_group|
          selected_count = categories.count do |category|
            category_group.include?(category)
          end

          next if selected_count <= 1

          raise InvalidResponse,
            "An outfit cannot contain multiple items from #{category_group.join(' or ')}"
        end
      end

      def validate_fragrance!(
        item_ids,
        fragrance_item_ids,
        fragrance_reason,
        items_by_id
      )
        unless fragrance_item_ids.uniq == fragrance_item_ids
          raise InvalidResponse, "Duplicate fragrance item IDs"
        end

        unless (fragrance_item_ids - item_ids).empty?
          raise InvalidResponse, "Fragrance items must be included in outfit items"
        end

        fragrance_item_ids.each do |id|
          unless items_by_id.fetch(id)[:category] == "perfume"
            raise InvalidResponse, "Fragrance items must belong to the perfume category"
          end
        end

        if fragrance_item_ids.size > 1
          raise InvalidResponse, "An outfit cannot contain multiple perfumes"
        end

        unless fragrance_reason.is_a?(String) && fragrance_reason.present?
          raise InvalidResponse, "Fragrance reason cannot be blank"
        end
      end
    end
  end
end
