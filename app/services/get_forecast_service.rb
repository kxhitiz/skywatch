class GetForecastService
  attr_reader :location

  def self.call(location:)
    new(location:).call
  end

  def initialize(location:)
    @location = location
  end

  def call
    zip_code = GeocodeAddressService.call(location:)[:zip_code]

    return error_result("Could not find location") unless zip_code

    cached = true
    forecast_data = Rails.cache.fetch(cache_key(zip_code), expires_in: 30.minutes) do
      cached = false
      FetchWeatherService.call(zip_code:)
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
      zip_code: zip_code,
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
