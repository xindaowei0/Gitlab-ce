# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::HealthStatus::Indicators::WalRate, :aggregate_failures, feature_category: :database do
  let(:feature_flag) { :db_health_check_wal_rate }
  let(:prometheus_alert_db_indicators_settings) do
    {
      prometheus_api_url: prometheus_url,
      wal_rate_sli_query: {
        main: sli_query_main,
        ci: sli_query_ci
      },
      wal_rate_slo: {
        main: slo_main,
        ci: slo_ci
      }
    }
  end

  context 'when querying pg_xlog_bytes_per_second' do
    it_behaves_like 'Prometheus Alert based health indicator' do
      let(:sli_query_main) { "avg(postgres:pg_xlog_bytes_per_second:rate5m{env='gprd', type='patroni'})" }
      let(:sli_query_ci) { "avg(postgres:pg_xlog_bytes_per_second:rate5m{env='gprd', type='patroni-ci'})" }
      let(:slo_main) { 100 }
      let(:slo_ci) { 100 }
      let(:sli_with_good_condition) { { main: 70, ci: 70 } }
      let(:sli_with_bad_condition) { { main: 120, ci: 120 } }

      let(:sli_with_good_condition_query) do
        [{ "value" => [1662423310.878, sli_with_good_condition[schema]] }]
      end

      let(:sli_with_bad_condition_query) do
        [{ "value" => [1662423310.878, sli_with_bad_condition[schema]] }]
      end
    end
  end

  context 'when querying postgres_replication_process_state_ratio' do
    it_behaves_like 'Prometheus Alert based health indicator' do
      let(:sli_query_main) { '1 - quantile_over_time(0.50, postgres_replication_process_state_ratio{env="gprd", type="patroni", process_type="walreceiver", process_state="S"}[5m])' } # rubocop:disable Layout/LineLength
      let(:sli_query_ci) { '1 - quantile_over_time(0.50, postgres_replication_process_state_ratio{env="gprd", type="patroni-ci", process_type="walreceiver", process_state="S"}[5m])' } # rubocop:disable Layout/LineLength
      let(:slo_main) { 0.7 }
      let(:slo_ci) { 0.7 }
      let(:sli_with_good_condition) { { main: %w[0.4333 0.6167 0.5], ci: %w[0.4333 0.6167 0.5] } }
      let(:sli_with_bad_condition) { { main: %w[0.8 0.7367 1 0.9541], ci: %w[0.8 0.7367 1 0.9541] } }

      let(:sli_with_good_condition_query) do
        [
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_good_condition[schema].sample] }
        ]
      end

      let(:sli_with_bad_condition_query) do
        [
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] },
          { "value" => [1713810220.629, sli_with_bad_condition[schema].sample] }
        ]
      end
    end
  end
end
