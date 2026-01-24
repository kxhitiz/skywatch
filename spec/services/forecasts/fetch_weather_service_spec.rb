require "rails_helper"

RSpec.describe Forecasts::FetchWeatherService do
  describe ".call" do
    context "when the API returns a successful response" do
      it "returns the weather forecast for a given zip code" do
        api_response = {
          "current" => {
            "temp" => 29.55,
            "weather" => [
              {
                "description" => "broken clouds",
              }
            ]
          },
          "daily" => [
            {
              "temp" => {
                "min" => 9.69,
                "max" => 30.35,
              },
            }
          ]
        }
        stub_request(:get, /api.openweathermap.org\/data\/3\.0\/onecall/).
          to_return(status: 200, body: api_response.to_json, headers: {})

        result = Forecasts::FetchWeatherService.call(lat: 30, lon: -104)

        expect(result).to eq({
          temperature: 29.55,
          high: 30.35,
          low: 9.69,
          condition: "broken clouds",
        })
      end
    end

    context "when the API returns an error response" do
      it "returns nil" do
        stub_request(:get, /api.openweathermap.org\/data\/3\.0\/onecall/).
          to_return(status: 500, body: "", headers: {})

        result = Forecasts::FetchWeatherService.call(lat: 30, lon: -104)

        expect(result).to be_nil
      end
    end
  end
end
