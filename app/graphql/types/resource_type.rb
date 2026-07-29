# frozen_string_literal: true

module Types
  class ResourceType < Types::BaseObject
    field :title, String, null: false
    field :description, String, null: false
    field :url, String, null: false
  end
end
