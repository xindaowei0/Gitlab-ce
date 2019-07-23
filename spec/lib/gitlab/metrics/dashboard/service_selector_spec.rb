# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::Metrics::Dashboard::ServiceSelector do
  describe '#call' do
    let(:arguments) { {} }

    subject { described_class.call(arguments) }

    it { is_expected.to be services::SystemDashboardService }

    context 'when just the dashboard path is provided' do
      let(:arguments) { { dashboard_path: '.gitlab/dashboards/test.yml' } }

      it { is_expected.to be services::ProjectDashboardService }

      context 'when the path is for the system dashboard' do
        let(:arguments) { { dashboard_path: system_path } }

        it { is_expected.to be services::SystemDashboardService }
      end
    end

    context 'when the embedded flag is provided' do
      let(:arguments) { { embedded: true } }

      it { is_expected.to be services::DefaultEmbedService }

      context 'when an incomplete set of dashboard identifiers are provided' do
        let(:arguments) { { embedded: true, dashboard_path: '.gitlab/dashboards/test.yml' } }

        it { is_expected.to be services::DefaultEmbedService }
      end

      context 'when all the dashboard identifiers are provided' do
        let(:arguments) do
          {
            embedded: true,
            dashboard_path: '.gitlab/dashboards/test.yml',
            group: 'Important Metrics',
            title: 'Total Requests',
            y_label: 'req/sec'
          }
        end

        it { is_expected.to be services::DynamicEmbedService }
      end

      context 'with a system dashboard and "custom" group' do
        let(:arguments) do
          {
            embedded: true,
            dashboard_path: system_path,
            group: PrometheusMetricEnums.group_details[:business][:group_title],
            title: 'Total Requests',
            y_label: 'req/sec'
          }
        end

        it { is_expected.to be services::CustomMetricEmbedService }
      end
    end
  end

  def services
    Gitlab::Metrics::Dashboard::Services
  end

  def system_path
    services::SystemDashboardService::SYSTEM_DASHBOARD_PATH
  end
end
