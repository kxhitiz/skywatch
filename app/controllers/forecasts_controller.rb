class ForecastsController < ApplicationController
  def index; end

  def show
    @location = params[:location]
  end
end
