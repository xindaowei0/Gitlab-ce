# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Aggregation::Engine, feature_category: :database do
  describe '.filters_mapping' do
    it 'raises NoMethodError' do
      expect { described_class.filters_mapping }.to raise_error(NoMethodError)
    end
  end

  describe '.metrics_mapping' do
    it 'raises NoMethodError' do
      expect { described_class.metrics_mapping }.to raise_error(NoMethodError)
    end
  end

  describe '.dimensions_mapping' do
    it 'raises NoMethodError' do
      expect { described_class.dimensions_mapping }.to raise_error(NoMethodError)
    end
  end

  describe '#execute_query' do
    it 'raises NoMethodError' do
      expect { described_class.new(context: nil).execute_query(nil) }.to raise_error(NoMethodError)
    end
  end
end
