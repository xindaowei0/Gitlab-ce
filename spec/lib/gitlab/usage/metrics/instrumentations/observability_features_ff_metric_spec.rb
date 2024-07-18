# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Usage::Metrics::Instrumentations::ObservabilityFeaturesFfMetric, feature_category: :product_analytics_data_management do
  context 'with FF enabled globally' do
    it_behaves_like 'a correct instrumented metric value', { time_frame: '7d', data_source: 'database' } do
      let(:expected_value) { -1 }
    end
  end

  context 'with FF enabled for specific groups' do
    before do
      stub_feature_flags(observability_features: false)
      stub_feature_flags(observability_features: create(:group))
      stub_feature_flags(observability_features: create(:group))
      stub_feature_flags(observability_features: create(:group))
    end

    it_behaves_like 'a correct instrumented metric value', { time_frame: '7d', data_source: 'database' } do
      let(:expected_value) { 3 }
    end
  end

  context 'with FF disabled' do
    before do
      stub_feature_flags(observability_features: false)
    end

    it_behaves_like 'a correct instrumented metric value', { time_frame: '7d', data_source: 'database' } do
      let(:expected_value) { 0 }
    end
  end
end
