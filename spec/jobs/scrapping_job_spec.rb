# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ScrappingJob do
  fixtures :tweets

  describe 'perform' do
    let(:tweet) { tweets(:ogp) }
    let(:service) { instance_double(ScrappingService) }

    it 'calls the ScrappingService' do
      allow(ScrappingService).to receive(:new).with(tweet).and_return(service)

      allow(service).to receive(:call)

      described_class.new.perform(record: tweet)

      expect(ScrappingService).to have_received(:new).with(tweet)
      expect(service).to have_received(:call)
    end

    context 'when the record is a Comment' do
      let(:comment) do
        Comment.create!(
          tweet: tweet,
          uuid: SecureRandom.uuid,
          content: 'This is exactly the ladder I needed: https://ogp.me/'
        )
      end

      it 'calls the ScrappingService with the comment' do
        allow(ScrappingService).to receive(:new).with(comment).and_return(service)

        allow(service).to receive(:call)

        described_class.new.perform(record: comment)

        expect(ScrappingService).to have_received(:new).with(comment)
        expect(service).to have_received(:call)
      end

      it 'round-trips the comment through the queue as a GlobalID' do
        allow(ScrappingService).to receive(:new).with(comment).and_return(service)

        allow(service).to receive(:call)

        serialized = described_class.new(record: comment).serialize

        expect(serialized['arguments'].first['record'])
          .to eq('_aj_globalid' => comment.to_global_id.to_s)

        ActiveJob::Base.execute(serialized)

        expect(ScrappingService).to have_received(:new).with(comment)
      end
    end
  end
end
