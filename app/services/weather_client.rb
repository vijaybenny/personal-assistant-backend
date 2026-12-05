
require "net/http"
require "json"
require "uri"

class WeatherClient
  BASE_URL = "https://api.open-meteo.com/v1/forecast"

  HOURLY_FIELDS = %w[
    temperature_2m
    apparent_temperature
    relative_humidity_2m
    precipitation_probability
    precipitation
    weather_code
    wind_speed_10m
  ].freeze

  def forecast(latitude:, longitude:, planned_for:)
    uri = URI(BASE_URL)

    uri.query = URI.encode_www_form(
      latitude: latitude,
      longitude: longitude,
      hourly: HOURLY_FIELDS.join(","),
      timezone: "UTC",
      forecast_days: 16
    )

    response = Net::HTTP.get_response(uri)

    unless response.is_a?(Net::HTTPSuccess)
      raise "Weather provider returned HTTP #{response.code}"
    end

    data = JSON.parse(response.body)

    planned_time = planned_for.utc.strftime("%Y-%m-%dT%H:00")

    index = data.dig("hourly", "time")&.index(planned_time)

    return unless index

    hourly = data.fetch("hourly")

    {
      temperature: hourly.dig("temperature_2m", index),
      feels_like: hourly.dig("apparent_temperature", index),
      humidity: hourly.dig("relative_humidity_2m", index),
      precipitation_probability: hourly.dig(
        "precipitation_probability", index
      ),
      precipitation: hourly.dig("precipitation", index),
      weather_code: hourly.dig("weather_code", index),
      wind_speed: hourly.dig("wind_speed_10m", index),
      planned_for: planned_for.iso8601
    }
  end
end
