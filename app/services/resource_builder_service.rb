# frozen_string_literal: true

class ResourceBuilderService
  def self.build(urls)
    resources = []
    urls.each do |url|
      og = OpenGraph.new(url, false)
      title = og.title
      type = og.type
      description = og.description
      og_url = og.url

      resource = Resource.new(title: title, type: type, description: description, url: og_url)

      images = ImageBuilderService.build(og.metadata[:image])
      resource.images = images

      resources << resource
    end

    resources
  end
end
