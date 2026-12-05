
module Ai
  module Context
    class WeatherBuilder
      def initialize(client: ::WeatherClient.new)
        @client = client
      end

      def call(location:, planned_for:)
        return unless location.present? && planned_for.present?

        forecast = client.forecast(
          latitude: location[:latitude],
          longitude: location[:longitude],
          planned_for: planned_for
        )

        return unless forecast

        {
          location: location.slice(:name, :source),
          forecast: forecast
        }
      rescue StandardError => e
        Rails.logger.warn(
          "Weather context unavailable: #{e.class} - #{e.message}"
        )

        nil
      end

      private

      attr_reader :client
    end
  end
end
