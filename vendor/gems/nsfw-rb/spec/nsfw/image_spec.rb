# frozen_string_literal: true

require 'spec_helper'
require 'open-uri'
require 'tempfile'

RSpec.describe NSFW::Image do
  describe '.predictions' do
    context 'with real model (requires ENV image URLs)' do
      let(:safe_image_url) { ENV['NSFW_TEST_SAFE_IMAGE_URL'] }
      let(:unsafe_image_url) { ENV['NSFW_TEST_UNSAFE_IMAGE_URL'] }

      def fetch_to_tempfile(url, prefix)
        file = Tempfile.new([prefix, File.extname(URI.parse(url).path).presence || '.jpg'])
        file.binmode
        URI.open(url) { |remote| file.write(remote.read) }
        file.rewind
        file
      end

      context 'when NSFW_TEST_SAFE_IMAGE_URL is set' do
        let(:temp_image) { fetch_to_tempfile(safe_image_url, 'safe_test') }

        after { temp_image&.close && temp_image&.unlink }

        it 'classifies safe image with high neutral score', skip: safe_image_url.nil? do
          predictions = described_class.predictions(temp_image.path)

          expect(predictions).to be_a(Hash)
          expect(predictions.keys).to contain_exactly('drawings', 'hentai', 'neutral', 'porn', 'sexy')
          expect(predictions['neutral']).to be > 0.5
        end
      end

      context 'when NSFW_TEST_UNSAFE_IMAGE_URL is set' do
        let(:temp_image) { fetch_to_tempfile(unsafe_image_url, 'unsafe_test') }

        after { temp_image&.close && temp_image&.unlink }

        it 'classifies unsafe image with high NSFW score', skip: unsafe_image_url.nil? do
          predictions = described_class.predictions(temp_image.path)

          nsfw_score = predictions['porn'].to_f + predictions['sexy'].to_f + predictions['hentai'].to_f
          expect(nsfw_score).to be > 0.5
        end
      end
    end

    context 'with mocked model' do
      let(:mock_image) { instance_double(described_class, tensor: [[[[0.5] * 3] * 224] * 224]) }
      let(:mock_predictions) do
        { 'neutral' => 0.90, 'drawings' => 0.03, 'hentai' => 0.02, 'porn' => 0.03, 'sexy' => 0.02 }
      end

      before do
        allow(described_class).to receive(:prepare!).and_return(mock_image)
        allow(described_class.model).to receive(:predict).and_return(mock_predictions)
      end

      it 'returns predictions hash with expected structure' do
        predictions = described_class.predictions('/fake/path.jpg')

        expect(predictions).to eq(mock_predictions)
      end
    end
  end

  describe '.safe?' do
    let(:mock_image) { instance_double(described_class, tensor: []) }

    before do
      allow(described_class).to receive(:prepare!).and_return(mock_image)
    end

    it 'returns true when neutral score meets threshold' do
      allow(described_class.model).to receive(:predict)
        .and_return({ 'neutral' => 0.90, 'porn' => 0.05, 'sexy' => 0.03, 'hentai' => 0.01, 'drawings' => 0.01 })

      expect(described_class.safe?('/fake/safe.jpg')).to be true
    end

    it 'returns false when neutral score is below threshold' do
      allow(described_class.model).to receive(:predict)
        .and_return({ 'neutral' => 0.30, 'porn' => 0.50, 'sexy' => 0.10, 'hentai' => 0.05, 'drawings' => 0.05 })

      expect(described_class.safe?('/fake/unsafe.jpg')).to be false
    end
  end

  describe '.unsafe?' do
    it 'returns inverse of safe?' do
      allow(described_class).to receive(:safe?).with('/fake/path.jpg').and_return(true)

      expect(described_class.unsafe?('/fake/path.jpg')).to be false
    end
  end
end
