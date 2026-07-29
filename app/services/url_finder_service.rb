# frozen_string_literal: true

require 'uri'

class UrlFinderService
  def self.find(text)
    URI.extract(text, ["http", "https"])
  end
end
