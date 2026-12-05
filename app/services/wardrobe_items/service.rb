module WardrobeItems
  class Service < ApplicationService
    def index(params = {})
      result = Api::PaginationService.new(collection(params), params).call

      success(result.records, meta: result.pagination)
    end

    def show(id)
      success(find_item(id))
    end

    def create(attributes)
      item = current_user.wardrobe_items.new(
        attributes.except(:image)
      )

      ActiveRecord::Base.transaction do
        item.save!
        attach_image(item, attributes[:image])
      end

      success(
        item,
        message: "Wardrobe item created successfully",
        status: :created
      )
    end

    def update(id, attributes)
      item = find_item(id)

      ActiveRecord::Base.transaction do
        update_record(item, attributes.except(:image))
        attach_image(item, attributes[:image]) if attributes[:image].present?
      end

      success(item, message: "Wardrobe item updated successfully")
    end

    def destroy(id)
      deactivate_item(find_item(id))

      no_content(message: "Wardrobe item deleted successfully")
    end

    def meta
      counts = current_user.wardrobe_items
                          .active_items
                          .group(:category)
                          .count

      result = WardrobeItem::CATEGORIES.index_with do |category|
        counts.fetch(category, 0)
      end

      success([], meta: result)
    end

    private

    def collection(params = {})
      items = current_user.wardrobe_items
                          .active_items
                          .includes(image_attachment: :blob)
                          .order(created_at: :desc)

      items = items.where(category: params[:category]) if params[:category].present?

      items
    end

    def find_item(id)
      find_record(collection, id)
    end

    def attach_image(item, image)
      item.image.attach(image) if image.present?
    end

    def deactivate_item(item)
      item.update!(active: false)
    end
  end
end
