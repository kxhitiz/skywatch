require "rails_helper"

RSpec.describe "Forecast Search", type: :system do
  describe "searching by address" do
    it "displays the forecast for the given address" do
      geo_data = { zip_code: "80202", lat: 39.7392, lon: -104.9903 }
      weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

      allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
      allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

      visit root_path
      fill_in "location", with: "3022 Walnut St"
      click_button "Get Forecast"

      expect(page).to have_content("Forecast for 3022 Walnut St")
      expect(page).to have_content("80202")
      expect(page).to have_content("72")
      expect(page).to have_content("High")
      expect(page).to have_content("78")
      expect(page).to have_content("Low")
      expect(page).to have_content("65")
    end

    it "shows cached indicator on subsequent request" do
      geo_data = { zip_code: "80202", lat: 39.7392, lon: -104.9903 }
      weather_data = { temperature: 72, high: 78, low: 65, condition: "Clear sky" }

      allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(geo_data)
      allow(Forecasts::FetchWeatherService).to receive(:call).and_return(weather_data)

      visit root_path
      fill_in "location", with: "3022 Walnut St"
      click_button "Get Forecast"

      visit root_path
      fill_in "location", with: "3022 Walnut St"
      click_button "Get Forecast"

      expect(page).to have_content("Cached")
    end

    it "displays error for invalid address" do
      allow(Forecasts::GeocodeAddressService).to receive(:call).and_return(nil)

      visit root_path
      fill_in "location", with: "InvalidAddress12345"
      click_button "Get Forecast"

      expect(page).to have_content("Could not find location")
    end
  end
end
