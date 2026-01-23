require "rails_helper"

RSpec.describe "Forecast Search", type: :system do
  describe "searching by address" do
    it "displays the forecast for the given address" do
      visit forecasts_path
      fill_in "location", with: "Denver, CO"
      click_button "Get Forecast"

      expect(page).to have_content("Current Weather for Denver, CO")
      expect(page).to have_content("Temperature:")
      expect(page).to have_content("Humidity:")
      expect(page).to have_content("Conditions:")
    end
  end
end
