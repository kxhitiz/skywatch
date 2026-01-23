class GeocodeAddressService
  def self.call(location:)
    new(location:).call
  end

  def initialize(location:)
    @location = location
  end

  def call
    { zip_code: "80021" }
  end
end
