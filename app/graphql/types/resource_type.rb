# frozen_string_literal: true

module Types
  class ResourceType < Types::BaseObject
    field :title, String, null: true
    field :type, String, null: true
    field :description, String, null: true
    field :url, String, null: true
    field :images, [Types::ImageType], null: true
  end
end
