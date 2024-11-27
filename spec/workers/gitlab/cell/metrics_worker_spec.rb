# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Cell::MetricsWorker, feature_category: :cell do
  subject(:worker) { described_class.new }

  describe '#perform' do
    before do
      allow(::Gitlab::Cell::Metrics::SequencesMetrics).to receive(:enabled?).and_return(false)
    end

    it_behaves_like 'an idempotent worker'

    it 'executes Gitlab::Cell::MetricsWorker' do
      expect(::Gitlab::Cell::Metrics::SequencesMetrics).to receive(:execute)

      worker.perform
    end
  end
end
