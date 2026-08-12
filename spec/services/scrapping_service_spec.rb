# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScrappingService do
  fixtures :tweets

  describe 'call' do
    subject { described_class.new(tweet).call }

    context 'when tweet content contains an URL' do
      let(:tweet) { tweets(:ogp) }

      context 'when URL defines an OpenGraph resource' do
        before do
          stub_request(:get, 'https://ogp.me/')
            .to_return(
              body: File.read('./spec/fixtures/success.html'),
              status: 200
            )
        end

        it 'creates a Resource' do
          expect { subject }.to change(Resource, :count).by(1)

          resource = tweet.resources.first

          expect(resource.title).to eq('Open Graph protocol')
          expect(resource.type).to eq('website')
          expect(resource.description).to eq('The Open Graph protocol enables any web page to become a rich object in a social graph.')
          expect(resource.url).to eq('https://ogp.me/')
        end

        it 'creates an Image' do
          expect { subject }.to change(Image, :count).by(1)

          image = tweet.resources.first.images.first

          expect(image.url).to eq('https://ogp.me/logo.png')
          expect(image.type).to eq('image/png')
          expect(image.width).to eq(300)
          expect(image.height).to eq(300)
          expect(image.alt).to eq('The Open Graph logo')
        end
      end
    end

    context 'when tweet content contains multiple URLs' do
      let(:tweet) do
        Tweet.create!(
          uuid: SecureRandom.uuid,
          content: 'Check https://ogp.me/ and https://example.com/'
        )
      end

      before do
        stub_request(:get, 'https://ogp.me/')
          .to_return(
            body: File.read('./spec/fixtures/success.html'),
            status: 200
          )

        stub_request(:get, 'https://example.com/')
          .to_return(
            body: File.read('./spec/fixtures/success.html'),
            status: 200
          )
      end

      it 'extracts all URLs and creates a Resource for each URL' do
        expect { subject }.to change(Resource, :count).by(2)

        expect(tweet.resources.count).to eq(2)
      end
    end

    context 'when the URL has no usable Open Graph metadata' do
      let(:tweet) do
        Tweet.create!(
          uuid: SecureRandom.uuid,
          content: 'Looks promising: https://example.com/'
        )
      end

      before do
        stub_request(:get, 'https://example.com/')
          .to_return(
            body: '<html><head><title>Plain page</title></head><body>No Open Graph here</body></html>',
            status: 200
          )
      end

      it 'does not create a Resource' do
        expect { subject }.not_to change(Resource, :count)
      end
    end

    context 'when the owner is a Comment' do
      subject { described_class.new(comment).call }

      let(:parent_tweet) { tweets(:ogp) }

      let(:comment) do
        Comment.create!(
          tweet: parent_tweet,
          uuid: SecureRandom.uuid,
          content: 'This is exactly the ladder I needed: https://ogp.me/'
        )
      end

      # The parent tweet was scrapped earlier and already owns its own resources.
      let!(:tweet_resource) do
        Resource.create!(
          resourceable: parent_tweet,
          title: 'Example Domain',
          url: 'https://example.com/'
        )
      end

      before do
        stub_request(:get, 'https://ogp.me/')
          .to_return(
            body: File.read('./spec/fixtures/success.html'),
            status: 200
          )
      end

      it 'creates a Resource owned by the comment' do
        expect { subject }.to change(Resource, :count).by(1)

        resource = comment.resources.first

        expect(resource.resourceable).to eq(comment)
        expect(resource.title).to eq('Open Graph protocol')
        expect(resource.url).to eq('https://ogp.me/')
      end

      it 'creates an Image for the comment resource' do
        expect { subject }.to change(Image, :count).by(1)

        image = comment.resources.first.images.first

        expect(image.url).to eq('https://ogp.me/logo.png')
        expect(image.type).to eq('image/png')
        expect(image.width).to eq(300)
        expect(image.height).to eq(300)
        expect(image.alt).to eq('The Open Graph logo')
      end

      it 'keeps the comment resources separate from the parent tweet resources' do
        subject

        expect(parent_tweet.reload.resources).to contain_exactly(tweet_resource)
        expect(comment.resources.map(&:url)).to eq(['https://ogp.me/'])
        expect(parent_tweet.resources.to_a & comment.resources.to_a).to be_empty
      end
    end

    context 'when tweet content does not contain an URL' do
      let(:tweet) do
        Tweet.new(
          uuid: SecureRandom.uuid,
          content: 'Today I learned something interesting'
        )
      end

      it 'raises a MissingUrlError' do
        expect { described_class.new(tweet).validate! }
          .to raise_error(
            MissingUrlError,
            'Content must contain at least one URL'
          )
      end
    end
  end
end
