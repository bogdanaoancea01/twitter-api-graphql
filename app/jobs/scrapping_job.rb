# frozen_string_literal: true

class ScrappingJob < ApplicationJob
  queue_as :default

  def perform(tweet_id:)
    tweet = Tweet.find(tweet_id)
    urls = ExtractUrls(tweet.content)
    resources = BuildResources(urls)

    tweet.resources = resources
    tweet.save!
  end


  private

  def ExtractUrls(content)
    URI.extract(content, ["http", "https"])
  end

  def BuildResources(urls)
    resources = []
    urls.each do |url|
      og = OpenGraph.new(url, false)
      title = og.title
      type = og.type
      description = og.description
      og_url = og.url

      resource = Resource.new(title: title, type: type, description: description, url: og_url)

      images = BuildImages(og.metadata[:image])
      resource.images = images

      resources << resource
    end

    resources
  end

  def BuildImages(data)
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
