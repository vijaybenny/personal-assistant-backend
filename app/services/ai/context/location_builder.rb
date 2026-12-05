
module Ai
  module Context
    class LocationBuilder
      def call(user:, request_location: nil)
        request_location = request_location&.to_h&.symbolize_keys

        if request_location.present?
          validate_coordinates!(request_location)

          return {
            name: request_location[:name],
            latitude: request_location[:latitude].to_f,
            longitude: request_location[:longitude].to_f,
            source: :device
          }
        end

        return unless user.preferred_latitude.present? &&
                      user.preferred_longitude.present?

        {
          name: user.preferred_location_name,
          latitude: user.preferred_latitude.to_f,
          longitude: user.preferred_longitude.to_f,
          source: :saved
        }
      end

      private

      def validate_coordinates!(location)
        latitude = Float(location.fetch(:latitude))
        longitude = Float(location.fetch(:longitude))

        raise ArgumentError, "Invalid latitude" unless (-90..90).cover?(latitude)
        raise ArgumentError, "Invalid longitude" unless (-180..180).cover?(longitude)
      rescue KeyError, TypeError, ArgumentError => e
        raise ArgumentError, "Invalid location coordinates: #{e.message}"
      end
    end
  end
end
