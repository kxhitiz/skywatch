module Forecasts
  class GeocodeAddressService
    SUPPORTED_COUNTRIES = ["us"].freeze

    def self.call(location:)
      new(location:).call
    end

    def initialize(location:)
      @location = location
    end

    def call
      result = Geocoder.search(location, params: { countrycodes: SUPPORTED_COUNTRIES.join(",") }).first

      return nil unless result

      {
        zip_code: result.postal_code,
        lat: result.latitude,
        lon: result.longitude,
      }

    rescue Geocoder::Error => e
      Rails.logger.error("Geocoding error: #{e.message}")
      nil
    end

    private

    attr_reader :location
  end
end
