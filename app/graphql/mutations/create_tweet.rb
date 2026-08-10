# frozen_string_literal: true

class Mutations::CreateTweet < Mutations::BaseMutation
  argument :content, String, required: true

  field :tweet, Types::TweetType, null: true
  field :errors, [String], null: false

  def resolve(content:)
    tweet = Tweet.new(content: content, uuid: SecureRandom.uuid)

    ScrappingService.new(tweet).validate!
    tweet.save!

    ScrappingJob.perform_later(tweet_id: tweet.id)

    tweet.save!

    {
      tweet: tweet,
      errors: []
    }
  rescue MissingUrlError => e
    {
      tweet: nil,
      errors: [e.message]
    }

  end
end
