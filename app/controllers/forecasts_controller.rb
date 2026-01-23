class ForecastsController < ApplicationController
  def index; end

  def show
    @location = params[:location]

    @service = GetForecastService.new(location: @location).call
  end
end
