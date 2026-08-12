# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GraphqlController, type: :request do
  describe 'tweets' do
    before do
      Image.delete_all
      Resource.delete_all
      Comment.delete_all
      Tweet.delete_all
    end

    let(:query) do
      <<~GQL
        query {
          tweets {
            uuid
            content
            resources {
              title
              images {
                url
              }
            }
            comments {
              uuid
              content
              resources {
                title
                images {
                  url
                }
              }
            }
          }
        }
      GQL
    end

    # A tweet with a resource and an image, plus a comment of its own with
    # a resource and an image, so every nested association has something to load.
    def seed_tweet
      tweet = Tweet.create!(
        uuid: SecureRandom.uuid,
        content: 'Today I learned https://ogp.me/'
      )
      tweet_resource = Resource.create!(
        resourceable: tweet,
        title: 'Open Graph protocol',
        url: 'https://ogp.me/'
      )
      Image.create!(resource: tweet_resource, url: 'https://ogp.me/logo.png')

      comment = Comment.create!(
        tweet: tweet,
        uuid: SecureRandom.uuid,
        content: 'This is exactly the ladder I needed: https://ogp.me/'
      )
      comment_resource = Resource.create!(
        resourceable: comment,
        title: 'Open Graph protocol',
        url: 'https://ogp.me/'
      )
      Image.create!(resource: comment_resource, url: 'https://ogp.me/logo.png')

      tweet
    end

    def count_queries
      count = 0

      counter = lambda do |_name, _start, _finish, _id, payload|
        next if payload[:cached]
        next if %w[SCHEMA TRANSACTION].include?(payload[:name])

        count += 1
      end

      ActiveSupport::Notifications.subscribed(counter, 'sql.active_record') { yield }

      count
    end

    it 'does not issue more queries as more tweets are added' do
      seed_tweet

      baseline = count_queries { post '/graphql', params: { query: query } }

      3.times { seed_tweet }

      scaled = count_queries { post '/graphql', params: { query: query } }

      expect(scaled).to eq(baseline)
    end
  end
end
