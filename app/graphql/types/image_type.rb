# frozen_string_literal: true

module Types
  class ImageType < Types::BaseObject
    field :url, String, null: true
    field :secure_url, String, null: true
    field :type, String, null: true
    field :width, String, null: true
    field :height, String, null: true
    field :alt, String, null: true
  end
end
