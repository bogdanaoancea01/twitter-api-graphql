# frozen_string_literal: true

module Types
  class MutationType < Types::BaseObject
    # # TODO: remove me
    # field :test_field, String, null: false,
    #   description: "An example field added by the generator"
    # def test_field
    #   "Hello World"
    # end

    field :create_tweet, mutation: Mutations::CreateTweet
    field :comment_create, mutation: Mutations::CommentCreate
  end
end
