require "rails_helper"

RSpec.describe "Forecast Search", type: :system do
  describe "searching by address" do
    it "displays the forecast for the given address" do
      visit forecasts_path
      fill_in "location", with: "Denver, CO"
      click_button "Get Forecast"

      expect(page).to have_content("Forecast for Denver, CO")
      expect(page).to have_content("ZIP")
      expect(page).to have_content("High")
      expect(page).to have_content("Low")
      expect(page).to have_link("Back", href: forecasts_path)
    end
  end
end
