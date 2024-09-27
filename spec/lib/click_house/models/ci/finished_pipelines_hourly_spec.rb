# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClickHouse::Models::Ci::FinishedPipelinesHourly, feature_category: :fleet_visibility do
  it_behaves_like 'a ci_finished_pipelines aggregation model', :ci_finished_pipelines_hourly

  describe '.validate_time_window', :freeze_time do
    subject(:validate_time_window) { described_class.validate_time_window(from_time, to_time) }

    context 'with time window of one week and 1 hour' do
      let(:from_time) { 1.hour.before(1.week.ago) }
      let(:to_time) { Time.current }

      it { is_expected.to be_nil }
    end

    context 'with time window of one week and 2 hours' do
      let(:from_time) { 2.hours.before(1.week.ago) }
      let(:to_time) { Time.current }

      it { is_expected.to eq("Maximum of 169 1-hour intervals can be requested") }
    end
  end
end
