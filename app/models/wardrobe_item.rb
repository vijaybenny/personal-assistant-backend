class WardrobeItem < ApplicationRecord
  MAX_IMAGE_SIZE = 5.megabytes
  CATEGORIES = %w[shirt tshirt pant shoes sandals perfume].freeze

  belongs_to :user

  has_one_attached :image

  validates :category, presence: true
  validates :color, presence: true
  validates :image, size: { less_than: MAX_IMAGE_SIZE, message: 'is too large' }

  scope :active_items, -> { where(active: true) }
end