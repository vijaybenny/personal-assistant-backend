module Api
  module V1
    class ProfileParameter
      def self.permitted_attributes
        %i[
          name
          preferred_location_name
          preferred_latitude
          preferred_longitude
        ]
      end
    end
  end
end