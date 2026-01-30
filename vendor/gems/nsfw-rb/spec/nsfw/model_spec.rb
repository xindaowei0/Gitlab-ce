# frozen_string_literal: true

require 'spec_helper'

RSpec.describe NSFW::Model do
  describe '#initialize' do
    it 'does not load model when lazy: true' do
      model = described_class.new(lazy: true)

      expect(model.loaded?).to be false
    end

    it 'loads model when lazy: false' do
      model = described_class.new(lazy: false)

      expect(model.loaded?).to be true
    end
  end

  describe '#loaded?' do
    it 'returns false before model is loaded' do
      model = described_class.new(lazy: true)

      expect(model.loaded?).to be false
    end

    it 'returns true after model is loaded' do
      model = described_class.new(lazy: false)

      expect(model.loaded?).to be true
    end
  end

  describe '#reshape_tensor' do
    subject(:model) { described_class.new(lazy: true) }

    it 'wraps tensor in batch dimension' do
      tensor = [[[0.5, 0.5, 0.5]]]
      reshaped = model.reshape_tensor(tensor)

      expect(reshaped).to eq([[[[0.5, 0.5, 0.5]]]])
      expect(reshaped.length).to eq(1)
    end
  end

  describe 'MODEL_PATH' do
    it 'points to existing ONNX model file' do
      expect(File.exist?(described_class::MODEL_PATH)).to be true
    end

    it 'is an ONNX file' do
      expect(described_class::MODEL_PATH).to end_with('.onnx')
    end
  end

  describe 'CATEGORIES' do
    it 'includes all expected categories' do
      expect(described_class::CATEGORIES).to contain_exactly(
        'drawings', 'hentai', 'neutral', 'porn', 'sexy'
      )
    end
  end

  describe 'SAFETY_THRESHOLD' do
    it 'is set to 0.85' do
      expect(described_class::SAFETY_THRESHOLD).to eq(0.85)
    end
  end
end
