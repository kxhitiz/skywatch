require "rails_helper"

RSpec.describe Forecasts::GeocodeAddressService do
  describe ".call" do
    context "when Geocoder returns results" do
      it "returns the zip code for a given location" do
        geocoder_result = double(
          postal_code: "80202", 
          latitude: 39.7392, 
          longitude: -104.9849,
        )
        allow(Geocoder).to receive(:search).and_return([geocoder_result])

        result = Forecasts::GeocodeAddressService.call(location: "Denver, CO")

        expect(result).to eq({ zip_code: "80202", lat: 39.7392, lon: -104.9849 })
      end
    end

    context "when Geocoder returns no results" do
      it "returns nil" do
        allow(Geocoder).to receive(:search).and_return([])

        result = Forecasts::GeocodeAddressService.call(location: "Unknown Place")

        expect(result).to be_nil
      end
    end
  end
end
