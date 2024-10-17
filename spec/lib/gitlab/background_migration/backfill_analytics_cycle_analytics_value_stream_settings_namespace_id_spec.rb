# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillAnalyticsCycleAnalyticsValueStreamSettingsNamespaceId,
  feature_category: :value_stream_management,
  schema: 20241017124709 do
  include_examples 'desired sharding key backfill job' do
    let(:batch_table) { :analytics_cycle_analytics_value_stream_settings }
    let(:backfill_column) { :namespace_id }
    let(:batch_column) { :value_stream_id }
    let(:backfill_via_table) { :analytics_cycle_analytics_group_value_streams }
    let(:backfill_via_column) { :group_id }
    let(:backfill_via_foreign_key) { :value_stream_id }
  end
end
