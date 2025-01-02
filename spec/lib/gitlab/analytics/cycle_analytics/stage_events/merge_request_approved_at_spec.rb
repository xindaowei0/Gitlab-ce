# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Analytics::CycleAnalytics::StageEvents::MergeRequestApprovedAt, feature_category: :value_stream_management do
  it_behaves_like 'value stream analytics event'
end
