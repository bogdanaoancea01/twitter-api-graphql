require 'rails_helper'

RSpec.describe GraphqlController, type: :request do
  describe 'tweets' do
    before do
      Image.delete_all
      Resource.delete_all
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
        tweet: tweet,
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
          }
        }
      GQL
    end

    it 'returns all tweets with their resources and images' do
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
                              ]
                            }
                          ]
                        }
                      )
    end
  end
end