# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GraphqlController, type: :request do
  describe 'commentCreate' do
    subject do
      post '/graphql', params: { query: query, variables: variables }
    end

    # A decoy, so attaching the comment to the right tweet is meaningful.
    let!(:other_tweet) do
      Tweet.create!(
        uuid: SecureRandom.uuid,
        content: 'Something else entirely: https://example.com/'
      )
    end

    let!(:tweet) do
      Tweet.create!(
        uuid: SecureRandom.uuid,
        content: 'Best thing I found in a while: https://ogp.me/'
      )
    end

    let(:query) do
      <<~GQL
        mutation($input: CommentCreateInput!) {
            commentCreate(input: $input) {
                comment {
                    uuid
                }
            }
        }
      GQL
    end

    let(:variables) do
      {
        "input": {
          "tweetUuid": tweet.uuid,
          "content": 'This is exactly the ladder I needed: https://ogp.me/'
        }
      }
    end

    it 'creates a comment on the tweet identified by the uuid' do
      expect { subject }.to change(Comment, :count).by(1)

      comment = Comment.last

      expect(comment.tweet).to eq(tweet)
      expect(comment.content).to eq('This is exactly the ladder I needed: https://ogp.me/')

      body = JSON.parse(response.body)

      expect(body.dig('data', 'commentCreate', 'comment', 'uuid')).to eq(comment.uuid)
    end

    it 'starts a ScrappingJob for the comment' do
      allow(ScrappingJob).to receive(:perform_later)

      subject

      expect(ScrappingJob).to have_received(:perform_later).with(record: Comment.last)
    end

    context 'when no tweet has the supplied uuid' do
      let(:variables) do
        {
          "input": {
            "tweetUuid": SecureRandom.uuid,
            "content": 'This is exactly the ladder I needed: https://ogp.me/'
          }
        }
      end

      it 'does not create a comment' do
        expect { subject }.not_to change(Comment, :count)
      end

      it 'returns a GraphQL error rather than a null comment' do
        subject

        body = JSON.parse(response.body)

        expect(body['errors'].map { |error| error['message'] })
          .to include('No tweet found for the supplied uuid')

        # The whole payload is null, so there is no comment field to be null.
        expect(body.dig('data', 'commentCreate')).to be_nil
      end
    end

    context 'when the content does not contain an URL' do
      let(:variables) do
        {
          "input": {
            "tweetUuid": tweet.uuid,
            "content": 'This is exactly the ladder I needed'
          }
        }
      end

      it 'does not create a comment' do
        expect { subject }.not_to change(Comment, :count)
      end

      it 'returns a GraphQL error' do
        subject

        body = JSON.parse(response.body)

        expect(body['errors'].map { |error| error['message'] })
          .to include('Content must contain at least one URL')
        expect(body.dig('data', 'commentCreate')).to be_nil
      end
    end
  end
end
