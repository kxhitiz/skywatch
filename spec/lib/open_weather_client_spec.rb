require "rails_helper"

RSpec.describe OpenWeatherClient do
  describe "#forecast" do
    it "returns parsed JSON when API returns successful response" do
      api_response = {
        "current" => { "temp" => 72.5 },
        "daily" => [{ "temp" => { "max" => 78, "min" => 65 } }]
      }

      stub_request(:get, /api.openweathermap.org\/data\/3\.0\/onecall/)
        .to_return(status: 200, body: api_response.to_json)

      client = OpenWeatherClient.new(api_key: "test_key")
      result = client.forecast(lat: 39.7392, lon: -104.9903)

      expect(result).to eq(api_response)
    end

    it "returns nil when API returns error response" do
      stub_request(:get, /api.openweathermap.org\/data\/3\.0\/onecall/)
        .to_return(status: 401, body: { "message" => "Invalid API key" }.to_json)

      client = OpenWeatherClient.new(api_key: "invalid_key")
      result = client.forecast(lat: 39.7392, lon: -104.9903)

      expect(result).to be_nil
    end
  end
end
