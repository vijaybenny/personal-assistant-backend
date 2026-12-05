class ProfileSerializer < ApplicationSerializer
  attributes :id,
             :name,
             :email

  attribute :preferred_location do |user|
    {
      name: user.preferred_location_name,
      latitude: user.preferred_latitude,
      longitude: user.preferred_longitude
    }
  end
end