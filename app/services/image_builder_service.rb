# frozen_string_literal: true

class ImageBuilderService
  def self.build(data)
    images = []
    data.map do |image|
      image_url = image[:_value]
      image_secure_url = image.dig(:secure_url, 0, :_value)
      image_type   = image.dig(:type, 0, :_value)
      image_width  = image.dig(:width, 0, :_value)
      image_height = image.dig(:height, 0, :_value)
      image_alt    = image.dig(:alt, 0, :_value)

      images << Image.new(url: image_url, secure_url: image_secure_url,
                          type: image_type, width: image_width, height: image_height, alt: image_alt)
    end

    images
  end
end
