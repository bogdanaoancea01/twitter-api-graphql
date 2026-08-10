# frozen_string_literal: true

class ScrappingJob < ApplicationJob
  queue_as :default

  def perform(tweet_id:)
    tweet = Tweet.find(tweet_id)
    ScrappingService.new(tweet).call

  end
end
