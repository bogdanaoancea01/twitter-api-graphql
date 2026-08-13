# frozen_string_literal: true

class Mutations::CommentCreate < Mutations::BaseMutation
  argument :tweet_uuid, ID, required: true
  argument :content, String, required: true

  field :comment, Types::CommentType, null: true

  def resolve(tweet_uuid:, content:)
    tweet = Tweet.find_by(uuid: tweet_uuid)

    raise GraphQL::ExecutionError, 'No tweet found for the supplied uuid' if tweet.nil?

    comment = tweet.comments.new(content: content, uuid: SecureRandom.uuid)

    ScrappingService.new(comment).validate!
    comment.save!

    ScrappingJob.perform_later(record: comment)

    { comment: comment }
  rescue MissingUrlError => e
    raise GraphQL::ExecutionError, e.message
  end
end
