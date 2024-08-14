# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CloudConnector::Config, feature_category: :cloud_connector do
  describe '.base_url' do
    it 'returns the base_url from Gitlab.config.cloud_connector' do
      allow(Gitlab.config.cloud_connector).to receive(:base_url).and_return('https://example.com')

      expect(described_class.base_url).to eq('https://example.com')
    end
  end

  describe '.base_uri' do
    it 'returns base_url as URI instance' do
      allow(described_class).to receive(:base_url).and_return('https://example.com:8080')

      expect(described_class.base_uri).to be_an_instance_of(URI::HTTPS)
      expect(described_class.base_uri).to eq(URI.parse('https://example.com:8080'))
    end
  end
end
