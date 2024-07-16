# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillEpicMetricsGroupId,
  feature_category: :metrics,
  schema: 20240716134517 do
  include_examples 'desired sharding key backfill job' do
    let(:batch_table) { :epic_metrics }
    let(:backfill_column) { :group_id }
    let(:backfill_via_table) { :epics }
    let(:backfill_via_column) { :group_id }
    let(:backfill_via_foreign_key) { :epic_id }
  end
end
