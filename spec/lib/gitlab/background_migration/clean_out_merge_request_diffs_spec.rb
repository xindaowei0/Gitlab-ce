# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::CleanOutMergeRequestDiffs, feature_category: :code_review_workflow, migration: :gitlab_main do
  let!(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }
  let!(:namespace) { table(:namespaces).create!(name: 'name', path: 'path', organization_id: organization.id) }
  let!(:project) { table(:projects).create!(namespace_id: namespace.id, project_namespace_id: namespace.id, organization_id: organization.id) }

  let!(:merge_requests_table)             { table(:merge_requests, primary_key: :id, database: :main) }
  let!(:merge_request_diffs_table)        { table(:merge_request_diffs, primary_key: :id, database: :main) }
  let!(:merge_request_diff_commits_table) { table(:merge_request_diff_commits, primary_key: :merge_request_diff_id, database: :main) }
  let!(:merge_request_diff_files_table)   { table(:merge_request_diff_files, primary_key: :merge_request_diff_id, database: :main) }
  let!(:merge_request_diff_details_table) { table(:merge_request_diff_details, primary_key: :merge_request_diff_id, database: :main) }

  # No merge requests will be deleted. Merged MRs will have non-latest diff records destroyed.
  let!(:open_merge_request)     { merge_requests_table.create!(state_id: 1, target_project_id: project.id, source_branch: 'feature_one', target_branch: 'main') }
  let!(:squashed_merge_request) { merge_requests_table.create!(state_id: 3, target_project_id: project.id, source_branch: 'feature_two', target_branch: 'main', squash: true) }
  let!(:merged_merge_request)   { merge_requests_table.create!(state_id: 3, target_project_id: project.id, source_branch: 'markdown', target_branch: 'main') }

  # Create two diffs per merge request, one as latest and one other
  let!(:open_merge_request_diff_1)     { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: open_merge_request.id) }
  let!(:open_merge_request_diff_2)     { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: open_merge_request.id) }
  let!(:squashed_merge_request_diff_1) { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: squashed_merge_request.id) }
  let!(:squashed_merge_request_diff_2) { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: squashed_merge_request.id) }
  let!(:merged_merge_request_diff_1)   { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: merged_merge_request.id) }
  let!(:merged_merge_request_diff_2)   { merge_request_diffs_table.create!(project_id: project.id, merge_request_id: merged_merge_request.id) }

  # Create one associated diff file per diff. These are cascade destroyed from the merge_request_diffs record
  let!(:open_merge_request_diff_file_1)     { merge_request_diff_files_table.create!(merge_request_diff_id: open_merge_request_diff_1.id, relative_order: 0, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }
  let!(:open_merge_request_diff_file_2)     { merge_request_diff_files_table.create!(merge_request_diff_id: open_merge_request_diff_2.id, relative_order: 1, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }
  let!(:squashed_merge_request_diff_file_1) { merge_request_diff_files_table.create!(merge_request_diff_id: squashed_merge_request_diff_1.id, relative_order: 0, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }
  let!(:squashed_merge_request_diff_file_2) { merge_request_diff_files_table.create!(merge_request_diff_id: squashed_merge_request_diff_2.id, relative_order: 1, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }
  let!(:merged_merge_request_diff_file_1)   { merge_request_diff_files_table.create!(merge_request_diff_id: merged_merge_request_diff_1.id, relative_order: 0, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }
  let!(:merged_merge_request_diff_file_2)   { merge_request_diff_files_table.create!(merge_request_diff_id: merged_merge_request_diff_2.id, relative_order: 1, new_file: true, renamed_file: false, deleted_file: false, too_large: false, a_mode: 0, b_mode: 100644, new_path: 'foo', old_path: 'foo') }

  # Create one associated diff commit per diff. These are cascade destroyed from the merge_request_diffs record
  let!(:open_merge_request_diff_commit_1)     { merge_request_diff_commits_table.create!(merge_request_diff_id: open_merge_request_diff_1.id, relative_order: 0, sha: '000000') }
  let!(:open_merge_request_diff_commit_2)     { merge_request_diff_commits_table.create!(merge_request_diff_id: open_merge_request_diff_2.id, relative_order: 1, sha: '000000') }
  let!(:squashed_merge_request_diff_commit_1) { merge_request_diff_commits_table.create!(merge_request_diff_id: squashed_merge_request_diff_1.id, relative_order: 0, sha: '000000') }
  let!(:squashed_merge_request_diff_commit_2) { merge_request_diff_commits_table.create!(merge_request_diff_id: squashed_merge_request_diff_2.id, relative_order: 1, sha: '000000') }
  let!(:merged_merge_request_diff_commit_1)   { merge_request_diff_commits_table.create!(merge_request_diff_id: merged_merge_request_diff_1.id, relative_order: 0, sha: '000000') }
  let!(:merged_merge_request_diff_commit_2)   { merge_request_diff_commits_table.create!(merge_request_diff_id: merged_merge_request_diff_2.id, relative_order: 1, sha: '000000') }

  # Create one associated diff detail per diff. These are cascade destroyed from the merge_request_diffs record
  let!(:open_merge_request_diff_detail_1)     { merge_request_diff_details_table.create!(merge_request_diff_id: open_merge_request_diff_1.id) }
  let!(:open_merge_request_diff_detail_2)     { merge_request_diff_details_table.create!(merge_request_diff_id: open_merge_request_diff_2.id) }
  let!(:squashed_merge_request_diff_detail_1) { merge_request_diff_details_table.create!(merge_request_diff_id: squashed_merge_request_diff_1.id) }
  let!(:squashed_merge_request_diff_detail_2) { merge_request_diff_details_table.create!(merge_request_diff_id: squashed_merge_request_diff_2.id) }
  let!(:merged_merge_request_diff_detail_1)   { merge_request_diff_details_table.create!(merge_request_diff_id: merged_merge_request_diff_1.id) }
  let!(:merged_merge_request_diff_detail_2)   { merge_request_diff_details_table.create!(merge_request_diff_id: merged_merge_request_diff_2.id) }

  let(:migration_attrs) do
    {
      start_id: merge_requests_table.minimum(:id),
      end_id: merge_requests_table.maximum(:id),
      batch_table: :merge_requests,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: ::ApplicationRecord.connection
    }
  end

  let!(:migration) { described_class.new(**migration_attrs) }

  before do
    open_merge_request.update!(latest_merge_request_diff_id: open_merge_request_diff_2.id)
    squashed_merge_request.update!(latest_merge_request_diff_id: squashed_merge_request_diff_2.id)
    merged_merge_request.update!(latest_merge_request_diff_id: merged_merge_request_diff_2.id)
  end

  describe '#perform' do
    it 'deletes all merge_request_diff records except for the latest', :aggregate_failures do
      expect { migration.perform }
        .to not_change { merge_requests_table.count }
        .and change { merge_request_diffs_table.count }.from(6).to(5)
        .and change { merge_request_diff_files_table.count }.from(6).to(5)
        .and change { merge_request_diff_commits_table.count }.from(6).to(5)
        .and change { merge_request_diff_details_table.count }.from(6).to(5)

      expect(merge_request_diffs_table.where(merge_request_id: open_merge_request.id).count).to eq(2)
      expect(merge_request_diffs_table.where(merge_request_id: squashed_merge_request.id).count).to eq(2)
      expect(merge_request_diffs_table.where(merge_request_id: merged_merge_request.id).count).to eq(1)

      expect(merge_request_diff_files_table.where(merge_request_diff_id: open_merge_request_diff_file_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_files_table.where(merge_request_diff_id: open_merge_request_diff_file_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_files_table.where(merge_request_diff_id: squashed_merge_request_diff_file_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_files_table.where(merge_request_diff_id: squashed_merge_request_diff_file_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_files_table.where(merge_request_diff_id: merged_merge_request_diff_file_1.merge_request_diff_id).count).to eq(0)
      expect(merge_request_diff_files_table.where(merge_request_diff_id: merged_merge_request_diff_file_2.merge_request_diff_id).count).to eq(1)

      expect(merge_request_diff_commits_table.where(merge_request_diff_id: open_merge_request_diff_commit_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_commits_table.where(merge_request_diff_id: open_merge_request_diff_commit_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_commits_table.where(merge_request_diff_id: squashed_merge_request_diff_commit_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_commits_table.where(merge_request_diff_id: squashed_merge_request_diff_commit_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_commits_table.where(merge_request_diff_id: merged_merge_request_diff_commit_1.merge_request_diff_id).count).to eq(0)
      expect(merge_request_diff_commits_table.where(merge_request_diff_id: merged_merge_request_diff_commit_2.merge_request_diff_id).count).to eq(1)

      expect(merge_request_diff_details_table.where(merge_request_diff_id: open_merge_request_diff_detail_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_details_table.where(merge_request_diff_id: open_merge_request_diff_detail_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_details_table.where(merge_request_diff_id: squashed_merge_request_diff_detail_1.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_details_table.where(merge_request_diff_id: squashed_merge_request_diff_detail_2.merge_request_diff_id).count).to eq(1)
      expect(merge_request_diff_details_table.where(merge_request_diff_id: merged_merge_request_diff_detail_1.merge_request_diff_id).count).to eq(0)
      expect(merge_request_diff_details_table.where(merge_request_diff_id: merged_merge_request_diff_detail_2.merge_request_diff_id).count).to eq(1)
    end
  end
end
