class User < ApplicationRecord
  has_many :wardrobe_items, dependent: :destroy

  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :validatable,
         :jwt_authenticatable,
         jwt_revocation_strategy: JwtDenylist
end