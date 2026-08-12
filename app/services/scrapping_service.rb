# frozen_string_literal: true

require 'uri'

class ScrappingService
  def initialize(owner)
    @owner = owner
  end

  def call
    urls = extract_urls(@owner.content)

    resources = build_resources(urls)

    @owner.resources = resources
  end

  def validate!
    raise MissingUrlError if extract_urls(@owner.content).empty?
  end

  private

  def extract_urls(content)
    URI.extract(content, %w[http https])
  end

  def build_resources(urls)
    urls.filter_map do |url|
      og = OpenGraph.new(url, false)

      # OpenGraph never raises, so an unreachable page or one without Open
      # Graph tags comes back with nil fields. Persisting that builds a
      # Resource the schema cannot serve.
      next unless usable?(og)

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

  # The fields ResourceType declares as non-null.
  def usable?(open_graph)
    open_graph.title.present? && open_graph.type.present? && open_graph.url.present?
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
