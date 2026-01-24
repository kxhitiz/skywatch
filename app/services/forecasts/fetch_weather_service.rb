module Forecasts
  class FetchWeatherService
    API_BASE_URL = "https://api.openweathermap.org/data/3.0/onecall"

    def self.call(lat:, lon:)
      new(lat:, lon:).call
    end

    def initialize(lat:, lon:)
      @lat = lat
      @lon = lon
    end

    def call
      response = fetch_weather
      return nil unless response.is_a?(Net::HTTPOK)

      parse_response(JSON.parse(response.body))
    rescue Net::OpenTimeout, Net::ReadTimeout, JSON::ParserError => e
      Rails.logger.error("Weather fetch error: #{e.message}")
      nil
    end

    private

    attr_reader :lat, :lon

    def fetch_weather
      uri = URI(API_BASE_URL)
      uri.query = URI.encode_www_form(
        lat:,
        lon:,
        appid: api_key,
        units: "imperial",
      )

      Net::HTTP.get_response(uri)
    end

    def api_key
      Rails.application.credentials.dig(:openweathermap, :api_key)
    end

    def parse_response(data)
      {
        temperature: data["current"]["temp"],
        high: data["daily"][0]["temp"]["max"],
        low: data["daily"][0]["temp"]["min"],
        condition: data["current"]["weather"][0]["description"],
      }
    end
  end
end
