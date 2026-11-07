class WardrobeItemSerializer < ApplicationSerializer
  attributes :id,
             :name,
             :category,
             :brand,
             :color,
             :created_at,
             :updated_at

  attribute :image_url do |item|
    if item.image.attached?
      Rails.application.routes.url_helpers.rails_blob_path(
        item.image,
        only_path: true
      )
    end
  end
end