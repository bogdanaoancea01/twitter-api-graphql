# frozen_string_literal: true

module Types
  class TweetType < Types::BaseObject
    field :content, String, null: false
    field :uuid, String, null: false
    field :resources, [Types::ResourceType], null: false
    field :comments, [Types::CommentType], null: false
  end
end
