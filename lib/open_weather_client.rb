class OpenWeatherClient
  BASE_URL = "https://api.openweathermap.org/data/3.0/onecall"

  def initialize(api_key: Rails.application.credentials.dig(:openweathermap, :api_key))
    @api_key = api_key
  end

  def forecast(lat:, lon:, units: "imperial")
    uri = URI(BASE_URL)
    uri.query = URI.encode_www_form(
      lat: lat,
      lon: lon,
      appid: @api_key,
      units: units
    )

    response = Net::HTTP.get_response(uri)
    return nil unless response.is_a?(Net::HTTPOK)

    JSON.parse(response.body)
  rescue Net::OpenTimeout, Net::ReadTimeout, JSON::ParserError => e
    Rails.logger.error("OpenWeatherClient error: #{e.message}")
    nil
  end

  private

  attr_reader :api_key
end
