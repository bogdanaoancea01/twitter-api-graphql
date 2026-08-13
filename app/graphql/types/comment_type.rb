# frozen_string_literal: true

module Types
  class CommentType < Types::BaseObject
    field :content, String, null: false
    field :uuid, String, null: false
    field :resources, [Types::ResourceType], null: false
  end
end
