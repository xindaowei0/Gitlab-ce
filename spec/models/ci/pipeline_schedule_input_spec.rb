# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PipelineScheduleInput, feature_category: :continuous_integration do
  subject { build(:ci_pipeline_schedule_input) }

  it { is_expected.to belong_to(:pipeline_schedule) }
end
