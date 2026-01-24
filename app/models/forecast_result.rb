class ForecastResult
  attr_reader :error_message, :temperature, :high, :low, :condition, :zip_code,
              :success, :cached

  def initialize(
    error_message: nil,
    success: nil,
    temperature: nil,
    high: nil,
    low: nil,
    condition: nil,
    zip_code: nil,
    cached: nil
  )
    @error_message = error_message
    @temperature = temperature
    @high = high
    @low = low
    @condition = condition
    @zip_code = zip_code
    @success = success
    @cached = cached
  end

  def success?
    error_message.nil?
  end

  def cached?
    cached == true
  end
end
