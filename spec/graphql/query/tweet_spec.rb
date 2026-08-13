require 'rails_helper'

RSpec.describe GraphqlController, type: :request do
  describe 'tweets' do
    before do
      Image.delete_all
      Resource.delete_all
      Comment.delete_all
      Tweet.delete_all
    end

    let!(:tweet) do
      Tweet.create!(
        uuid: SecureRandom.uuid,
        content: 'Today I learned https://ogp.me/'
      )
    end

    let!(:resource) do
      Resource.create!(
        resourceable: tweet,
        title: 'Open Graph protocol',
        description: 'The Open Graph protocol enables any web page to become a rich object in a social graph.',
        url: 'https://ogp.me/'
      )
    end

    let!(:image) do
      Image.create!(
        resource: resource,
        url: 'https://ogp.me/logo.png'
      )
    end

    let!(:comment) do
      Comment.create!(
        tweet: tweet,
        uuid: SecureRandom.uuid,
        content: 'This is exactly the ladder I needed: https://ogp.me/'
      )
    end

    let!(:comment_resource) do
      Resource.create!(
        resourceable: comment,
        title: 'Open Graph protocol',
        description: 'The Open Graph protocol enables any web page to become a rich object in a social graph.',
        url: 'https://ogp.me/'
      )
    end

    let!(:comment_image) do
      Image.create!(
        resource: comment_resource,
        url: 'https://ogp.me/logo.png'
      )
    end

    let(:query) do
      <<~GQL
        query {
          tweets {
            uuid
            content
            resources {
              title
              description
              url
              images {
                url
              }
            }
            comments {
              uuid
              content
              resources {
                title
                description
                url
                images {
                  url
                }
              }
            }
          }
        }
      GQL
    end

    context 'when a comment links to a page with no Open Graph metadata' do
      before do
        stub_request(:get, 'https://example.com/')
          .to_return(
            body: '<html><head><title>Plain page</title></head><body>Nothing here</body></html>',
            status: 200
          )

        bad_comment = Comment.create!(
          tweet: tweet,
          uuid: SecureRandom.uuid,
          content: 'Dead end: https://example.com/'
        )

        ScrappingService.new(bad_comment).call
      end

      it 'still returns every tweet rather than nulling the whole query' do
        post '/graphql', params: { query: query }

        body = JSON.parse(response.body)

        expect(body['errors']).to be_nil
        expect(body.dig('data', 'tweets')).to be_present
      end
    end

    it 'returns all tweets with their resources, images and comments' do
      post '/graphql', params: { query: query }

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)

      expect(body).to eq(
        'data' => {
          'tweets' => [
            {
              'uuid' => tweet.uuid,
              'content' => tweet.content,
              'resources' => [
                {
                  'title' => resource.title,
                  'description' => resource.description,
                  'url' => resource.url,
                  'images' => [
                    {
                      'url' => image.url
                    }
                  ]
                }
              ],
              'comments' => [
                {
                  'uuid' => comment.uuid,
                  'content' => comment.content,
                  'resources' => [
                    {
                      'title' => comment_resource.title,
                      'description' => comment_resource.description,
                      'url' => comment_resource.url,
                      'images' => [
                        {
                          'url' => comment_image.url
                        }
                      ]
                    }
                  ]
                }
              ]
            }
          ]
        }
      )
    end
  end
end
