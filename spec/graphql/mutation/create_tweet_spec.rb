require 'rails_helper'

RSpec.describe GraphqlController, type: :request do
  describe 'tweetCreate' do
    let(:query) do
      <<~GQL
        mutation($input: CreateTweetInput!) {
            createTweet(input: $input) {
                tweet {
                    uuid
                }
            }
        }
      GQL
    end

    let(:variables) do
      {
        "input": {
          "content": 'Best thing I found in a while: https://ogp.me/'
        }
      }
    end

    subject do
      post '/graphql', params: { query: query, variables: variables }
    end

    it 'returns success' do
      subject

      expect(response).to have_http_status(:ok)
    end

    it 'saves a tweet in the database' do
      expect do
        subject
      end.to change { Tweet.count }.by(1)

      last_tweet = Tweet.last
      expect(last_tweet).to be_present
      expect(last_tweet.content).to eq('Best thing I found in a while: https://ogp.me/')
    end

    it 'starts an ScrappingJob' do
      expect(ScrappingJob).to receive(:perform_later).with(anything)

      subject
    end
  end
end
