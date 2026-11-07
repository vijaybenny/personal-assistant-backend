module WardrobeItems
  class Service < ApplicationService
    def index(params = {})
      result = Api::PaginationService.new(collection, params).call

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
      destroy_record(find_item(id))

      no_content(message: "Wardrobe item deleted successfully")
    end

    private

    def collection
      current_user.wardrobe_items
                  .includes(image_attachment: :blob)
                  .order(created_at: :desc)
    end

    def find_item(id)
      find_record(collection, id)
    end

    def attach_image(item, image)
      item.image.attach(image) if image.present?
    end
  end
end
