class ForecastsController < ApplicationController
  def index; end

  def show
    @location = params[:location]
    @service = Forecasts::GetForecastService.call(location: @location)
  end
end
