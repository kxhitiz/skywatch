module Forecasts
  class GetForecastService < ApplicationService
    attr_reader :location

    def initialize(location:)
      @location = location
    end

    def call
      geo_data = GeocodeAddressService.call(location:)
      zip_code = geo_data&.dig(:zip_code)

      # Currently only addressable locations with zip codes are supported
      return error_result("Could not find location") unless zip_code

      cached = true
      forecast_data = Rails.cache.fetch(cache_key(zip_code), expires_in: 30.minutes) do
        cached = false
        FetchWeatherService.call(lat: geo_data[:lat], lon: geo_data[:lon])
      end

      return error_result("Could not fetch forecast") unless forecast_data

      build_result(forecast_data, zip_code, cached)
    end

    private

    def build_result(forecast_data, zip_code, cached)
      ForecastResult.new(
        success: true,
        temperature: forecast_data[:temperature],
        high: forecast_data[:high],
        low: forecast_data[:low],
        condition: forecast_data[:condition],
        zip_code:,
        cached:,
      )
    end

    def error_result(message)
      ForecastResult.new(
        success: false,
        error_message: message
      )
    end

    def cache_key(zip_code)
      "forecast_#{zip_code}"
    end
  end
end
