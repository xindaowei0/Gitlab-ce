# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Cell::Metrics::SequencesMetrics, feature_category: :cell do
  subject(:metrics) { described_class.new }

  shared_examples 'not setting any metric' do
    it "does not fetch metrics when it's not enabled" do
      expect(prometheus_metrics).not_to receive(:fetch)

      metrics.execute
    end
  end

  shared_examples 'setting the proper metrics' do
    it 'sets proper gauge_cell_sequences_current_value_metrics' do
      expect(prometheus_metrics).to receive(:fetch).with(metric_name)

      metrics_data.each do |metric_data|
        expect(metric).to receive(:set).with(*metric_data)
      end

      metrics.execute
    end
  end

  describe '#execute' do
    let(:topology_service_enabled) { true }
    let(:has_configured_cell) { true }
    let(:cell_info) { Gitlab::Cells::TopologyService::CellInfo.new(name: 'cell-1') }
    let(:prometheus_metrics) { Gitlab::Cell::PrometheusMetrics }

    before do
      allow_next_instance_of(Gitlab::TopologyServiceClient::CellService) do |instance|
        allow(instance).to receive(:get_cell_info).and_return(cell_info)
      end

      allow(Settings).to(
        receive_messages(topology_service_enabled?: topology_service_enabled, has_configured_cell?: has_configured_cell)
      )
    end

    context 'when topology service is disabled' do
      let(:topology_service_enabled) { false }

      it_behaves_like 'not setting any metric'
    end

    context 'when has no configured cell' do
      let(:has_configured_cell) { false }

      it_behaves_like 'not setting any metric'
    end

    context 'when cell info is not available via topology service' do
      let(:cell_info) { nil }

      it_behaves_like 'not setting any metric'
    end

    context 'when cell and topology service has a proper configuration' do
      let(:metric) { instance_double(Prometheus::Client::Gauge, set: true) }
      let(:dbs) { class_double(Gitlab::Database::EachDatabase).as_stubbed_const }
      let(:connections) do
        {
          main: instance_double(
            ActiveRecord::ConnectionAdapters::PostgreSQLAdapter,
            select_rows: [['main_seq_one', 1, 100_000, nil]]
          ),
          ci: instance_double(
            ActiveRecord::ConnectionAdapters::PostgreSQLAdapter,
            select_rows: [['ci_seq_one', 1, 200_000, 500]]
          )
        }
      end

      let(:metrics_data) do
        [
          [{ db: 'main', sequence_name: 'main_seq_one', cell_name: 'cell-1' }, nil],
          [{ db: 'ci', sequence_name: 'ci_seq_one', cell_name: 'cell-1' }, 500]
        ]
      end

      before do
        allow(dbs).to receive(:each_connection).and_yield(connections[:main], 'main').and_yield(connections[:ci], 'ci')
        allow(prometheus_metrics).to receive(:fetch).and_return(metric)
      end

      context 'when fetching data for current value metrics' do
        let(:metric_name) { :gauge_cell_sequences_current_value_metrics }

        it_behaves_like 'setting the proper metrics'
      end

      context 'when fetching data for max value metrics' do
        let(:metric_name) { :gauge_cell_sequences_max_value_metrics }

        it_behaves_like 'setting the proper metrics'
      end

      context 'when fetching data for min value metrics' do
        let(:metric_name) { :gauge_cell_sequences_min_value_metrics }

        it_behaves_like 'setting the proper metrics'
      end
    end
  end
end
