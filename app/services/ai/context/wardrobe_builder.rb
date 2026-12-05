
module Ai
  module Context
    class WardrobeBuilder
      SUPPORTED_IMAGE_TYPES = %w[
        image/jpeg
        image/png
        image/gif
        image/webp
      ].freeze

      def call(user:, excluded_item_ids: [])
        items = user.wardrobe_items
          .active_items
          .where.not(id: excluded_item_ids)
          .includes(image_attachment: :blob)
          .order(:category, :id)

        {
          wardrobe_items: items.map { |item| item_attributes(item) },
          images: items.filter_map { |item| image_data(item) }
        }
      end

      private

      def item_attributes(item)
        {
          id: item.id,
          name: item.name,
          category: item.category,
          subcategory: item.subcategory,
          brand: item.brand,
          color: item.color,
          description: item.description,
          has_image: item.image.attached?
        }.compact
      end

      def image_data(item)
        return unless item.image.attached?

        blob = item.image.blob

        unless SUPPORTED_IMAGE_TYPES.include?(blob.content_type)
          raise ArgumentError,
            "Unsupported image type for wardrobe item ##{item.id}"
        end

        {
          item_id: item.id,
          mime_type: blob.content_type,
          data: blob.download
        }
      end
    end
  end
end
