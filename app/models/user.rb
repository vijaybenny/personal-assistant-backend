class User < ApplicationRecord
  has_many :wardrobe_items, dependent: :destroy
  has_many :outfit_recommendation_conversations, dependent: :destroy

  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :validatable,
         :jwt_authenticatable,
         jwt_revocation_strategy: JwtDenylist

  validates :name, presence: true
  validates :preferred_latitude,
          numericality: { in: -90..90 },
          allow_nil: true

  validates :preferred_longitude,
            numericality: { in: -180..180 },
            allow_nil: true
end