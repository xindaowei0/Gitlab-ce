# frozen_string_literal: true

RSpec.describe Gitlab::Grape::Openapi::Generator do
  subject(:generator) { described_class.new(api_classes, options) }

  let(:api_classes) { [double('API')] }
  let(:options) { { base_path: '/api' } }

  describe '#generate' do
    it 'returns empty JSON string' do
      expect(generator.generate).to eq('{}')
    end
  end
end
