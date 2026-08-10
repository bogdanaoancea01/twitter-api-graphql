# frozen_string_literal: true

module Types
  class ResourceType < Types::BaseObject
    field :title, String, null: false
    field :type, String, null: false
    field :description, String, null: true
    field :url, String, null: false
    field :images, [Types::ImageType], null: false
  end
end
