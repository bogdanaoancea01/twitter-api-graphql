# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UrlFinderService do
  describe '.find' do
    context 'when there are URLs in the given text' do
      let(:text) { 'Best thing I found in a while: https://12ft.io/' }
      let(:expected_url) { 'https://12ft.io/' }
      it 'returns an array of URLs' do
        result = described_class.find(text)

        expect(result).to be_an(Array)
        expect(result[0]).to eq(expected_url)
      end
    end

    context 'when there are no URLs in the given text' do
      let(:text) { 'Best thing I found in a while:' }
      it 'returns an empty array' do
        result = described_class.find(text)

        expect(result).to be_an(Array)
        expect(result).to be_empty
      end
    end
  end
end