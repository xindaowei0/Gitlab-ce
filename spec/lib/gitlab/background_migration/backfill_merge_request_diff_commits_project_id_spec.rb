# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillMergeRequestDiffCommitsProjectId,
  feature_category: :code_review_workflow,
  schema: 20241017130544 do
  include_examples 'desired sharding key backfill job' do
    let(:batch_table) { :merge_request_diff_commits }
    let(:backfill_column) { :project_id }
    let(:batch_column) { :merge_request_diff_id }
    let(:backfill_via_table) { :merge_request_diffs }
    let(:backfill_via_column) { :project_id }
    let(:backfill_via_foreign_key) { :merge_request_diff_id }
  end
end
