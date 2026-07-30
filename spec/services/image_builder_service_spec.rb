# frozen_string_literal: true

RSpec.describe ImageBuilderService do
  describe '.build' do
    context 'when metadata about the image exists' do
      let(:data) { [{_value: "https://ogp.me/logo.png", type: [{_value: "image/png"}], width: [{_value: "300"}], height: [{_value: "300"}], alt: [{_value: "The Open Graph logo"}]}] }
      let(:expected_url) { 'https://ogp.me/logo.png' }
      let(:expected_secure_url) { nil }
      let(:expected_type) { 'image/png' }
      let(:expected_width) { '300' }
      let(:expected_height) { '300' }
      let(:expected_alt) { 'The Open Graph logo' }

      it 'returns an array of images' do
        result = described_class.build(data)

        expect(result).to be_a(Array)
        expect(result.count).to eq(1)
        expect(result.first).to be_a(Image)
      end

      it 'saves the open graph protocol information into a Resource object' do
        result = described_class.build(data)
        expect(result.first.url).to eq(expected_url)
        expect(result.first.secure_url).to eq(expected_secure_url)
        expect(result.first.type).to eq(expected_type)
        expect(result.first.width).to eq(expected_width)
        expect(result.first.height).to eq(expected_height)
        expect(result.first.alt).to eq(expected_alt)
      end
    end
  end
end