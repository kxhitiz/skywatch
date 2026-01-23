class FetchWeatherService
  def self.call(zip_code:)
    new(zip_code:).call
  end

  def initialize(zip_code:)
    @zip_code = zip_code
  end

  def call
    {
      temperature: "75°F",
      high: "80°F",
      low: "65°F",
      condition: "Sunny",
    }
  end
end
