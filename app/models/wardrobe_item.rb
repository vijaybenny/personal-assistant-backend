class WardrobeItem < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  validates :category, presence: true
  validates :color, presence: true
end