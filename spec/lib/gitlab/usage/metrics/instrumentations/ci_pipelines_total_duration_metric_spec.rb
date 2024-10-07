# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Usage::Metrics::Instrumentations::CiPipelinesTotalDurationMetric, feature_category: :service_ping do
  let(:pipeline_duration) { 42 }
  let(:expected_value) { pipeline_duration }

  before do
    create(:ci_pipeline, duration: pipeline_duration)
  end

  it_behaves_like 'a correct instrumented metric value', { time_frame: 'all', data_source: 'database' }
end
