# frozen_string_literal: true

class Mutations::CreateTweet < Mutations::BaseMutation
  argument :content, String, required: true

  field :tweet, Types::TweetType, null: false
  field :errors, [String], null: false

  def resolve(content:)
    tweet = Tweet.create!(content: content, uuid: SecureRandom.uuid)

    ScrappingJob.perform_later(tweet_id: tweet.id)

    {
      tweet: tweet
    }

  end
end
