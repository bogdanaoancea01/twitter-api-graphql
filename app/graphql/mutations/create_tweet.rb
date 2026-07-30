# frozen_string_literal: true

class Mutations::CreateTweet < Mutations::BaseMutation
  argument :content, String, required: true

  field :tweet, Types::TweetType, null: false
  field :errors, [String], null: false

  def resolve(content:)
    tweet = Tweet.new(content: content, uuid: SecureRandom.uuid)
    urls = UrlFinderService.find(tweet.content)
    resources = ResourceBuilderService.build(urls)
    tweet.resources = resources

    if tweet.save
      {
        tweet: tweet,
        errors: []
      }
    else
      {
        tweet: nil,
        errors: tweet.errors.full_messages
      }
    end
  end
end
