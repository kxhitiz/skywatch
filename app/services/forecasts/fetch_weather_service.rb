module Forecasts
  class FetchWeatherService < ApplicationService
    def initialize(lat:, lon:, client: OpenWeatherClient.new)
      @lat = lat
      @lon = lon
      @client = client
    end

    def call
      data = client.forecast(lat:, lon:)
      return nil unless data

      parse_response(data)
    end

    private

    attr_reader :lat, :lon, :client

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
