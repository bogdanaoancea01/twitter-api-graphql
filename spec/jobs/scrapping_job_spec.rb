# frozen_string_literal: true

require 'rails_helper'

require 'rails_helper'

RSpec.describe ScrappingJob do
  fixtures :tweets

  describe 'perform' do
    let(:tweet) { tweets(:ogp) }
    let(:service) { instance_double(ScrappingService) }

    it 'calls the ScrappingService' do
      allow(ScrappingService).to receive(:new).with(tweet).and_return(service)

      allow(service).to receive(:call)

      described_class.new.perform(tweet_id: tweet.id)

      expect(ScrappingService).to have_received(:new).with(tweet)
      expect(service).to have_received(:call)
    end
  end
end