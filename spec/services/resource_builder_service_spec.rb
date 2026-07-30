# frozen_string_literal: true

RSpec.describe ResourceBuilderService do
  describe '.build' do
    context 'when there is a URL in the input' do
      let(:urls) { ['https://ogp.me', 'https://github.com/'] }
      let(:expected_title) { 'Open Graph protocol' }
      let(:expected_type) { 'website' }
      let(:expected_description) { 'The Open Graph protocol enables any web page to become a rich object in a social graph.' }
      let(:expected_url) { 'https://ogp.me/' }

      it 'builds an array of resources' do
        result = described_class.build(urls)
        expect(result).to be_a(Array)
        expect(result.count).to eq(2)
        expect(result.first).to be_a(Resource)
      end

      it 'saves the open graph protocol information into a Resource object' do
        result = described_class.build(urls)
        expect(result.first.title).to eq(expected_title)
        expect(result.first.type).to eq(expected_type)
        expect(result.first.description).to eq(expected_description)
        expect(result.first.url).to eq(expected_url)
      end
    end
  end
end