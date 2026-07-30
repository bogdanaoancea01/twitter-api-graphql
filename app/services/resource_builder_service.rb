# frozen_string_literal: true

class ResourceBuilderService
  def self.build(urls)
    resources = []
    urls.each do |url|
      og = OpenGraph.new(url)
      title = og.title
      description = og.description
      og_url = og.url

      puts og.metadata
      resources << Resource.new(title: title, description: description, url: og_url)
    end

    resources
  end
end
