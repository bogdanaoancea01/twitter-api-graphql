# frozen_string_literal: true

require 'uri'

class ScrappingService
  def initialize(tweet)
    @tweet = tweet
  end

  def call
    urls = extract_urls(@tweet.content)

    resources = build_resources(urls)

    @tweet.resources = resources
  end

  def validate!
    raise MissingUrlError if extract_urls(@tweet.content).empty?
  end

  private

  def extract_urls(content)
    URI.extract(content, ['http', 'https'])
  end

  def build_resources(urls)
    urls.map do |url|
      og = OpenGraph.new(url, false)

      resource = Resource.new(
        title: og.title,
        type: og.type,
        description: og.description,
        url: og.url
      )

      resource.images = build_images(Array(og.metadata[:image]))
      resource
    end
  end

  def build_images(data)
    data.map do |image|
      Image.new(
        url: image[:_value],
        secure_url: image.dig(:secure_url, 0, :_value),
        type: image.dig(:type, 0, :_value),
        width: image.dig(:width, 0, :_value),
        height: image.dig(:height, 0, :_value),
        alt: image.dig(:alt, 0, :_value)
      )
    end
  end
end
