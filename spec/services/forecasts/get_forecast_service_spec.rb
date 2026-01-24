require "rails_helper"

RSpec.describe Forecasts::GetForecastService do
  describe ".call" do
    before { Rails.cache.clear }

    context "when geocoding and weather fetch succeed" do
      it "returns a successful forecast result" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }
        weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

        allow(Forecasts::GeocodeAddressService).to receive(:call)
          .with(location: "4631 Kipling Pl")
          .and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call)
          .with(lat: 39.7392, lon: -104.9903)
          .and_return(weather_data)

        result = described_class.call(location: "4631 Kipling Pl")

        expect(result).to be_success
        expect(result.temperature).to eq(72)
        expect(result.high).to eq(78)
        expect(result.low).to eq(65)
        expect(result.condition).to eq("Clear sky")
        expect(result.zip_code).to eq("80021")
      end

      it "returns cached: false on first request" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }
        weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

        allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

        result = described_class.call(location: "4631 Kipling Pl")

        expect(result).not_to be_cached
      end
    end

    context "when geocoding fails" do
      it "returns an error result" do
        allow(Forecasts::GeocodeAddressService).to receive(:call)
          .with(location: "Invalid Location")
          .and_return(nil)

        result = described_class.call(location: "Invalid Location")

        expect(result).not_to be_success
        expect(result.error_message).to eq("Could not find location")
      end
    end

    context "when geocoding returns nil zip_code" do
      it "returns an error result" do
        geo_data = { zip_code: nil, lat: 39.7392, lon: -104.9903 }

        allow(Forecasts::GeocodeAddressService).to receive(:call)
          .with(location: "Denver, CO")
          .and_return(geo_data)

        result = described_class.call(location: "Denver, CO")

        expect(result).not_to be_success
        expect(result.error_message).to eq("Could not find location")
      end
    end

    context "when weather fetch fails" do
      it "returns an error result" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }

        allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call).and_return(nil)

        result = described_class.call(location: "4631 Kipling Pl")

        expect(result).not_to be_success
        expect(result.error_message).to eq("Could not fetch forecast")
      end
    end

    context "when result is cached" do
      it "returns cached: true on subsequent requests" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }
        weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

        allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

        described_class.call(location: "80021")
        result = described_class.call(location: "80021")

        expect(result).to be_cached
      end

      it "does not call Forecasts::FetchWeatherService on subsequent requests" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }
        weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

        allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

        described_class.call(location: "4631 Kipling Pl")
        described_class.call(location: "4631 Kipling Pl")

        expect(Forecasts::FetchWeatherService).to have_received(:call).once
      end
    end

    context "when different locations with same zip code" do
      it "uses cached result for same zip code" do
        geo_data = { zip_code: "80021", lat: 39.7392, lon: -104.9903 }
        weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

        allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
        allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

        described_class.call(location: "4631 Kipling Pl")
        result = described_class.call(location: "Downtown 4631 Kipling Pl")

        expect(result).to be_cached
        expect(Forecasts::FetchWeatherService).to have_received(:call).once
      end
    end
  end
end
