# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::PlaceholderReferences, feature_category: :importers do
  describe '.cache_key' do
    it 'builds the cache key correctly' do
      cache_key = described_class.cache_key(:test_source, 123)

      expect(cache_key).to eq('placeholder-references:test_source:123')
    end
  end
end
