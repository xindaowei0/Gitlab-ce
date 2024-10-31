# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillPartitionedMergeRequestDiffCommits,
  :migration_with_transaction,
  feature_category: :code_review_workflow do
  let(:connection) { ApplicationRecord.connection }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:merge_requests) { table(:merge_requests) }
  let(:merge_request_diffs) { table(:merge_request_diffs) }
  let(:merge_request_diff_commits) { table(:merge_request_diff_commits) }
  let(:merge_request_diff_commits_b5377a7a34) { table(:merge_request_diff_commits_b5377a7a34) }

  let(:namespace) { namespaces.create!(name: 'test', path: 'test') }

  let(:project) do
    projects.create!(
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      name: 'test',
      path: 'test'
    )
  end

  let(:merge_request) do
    merge_requests.create!(
      target_project_id: project.id,
      target_branch: 'main',
      source_branch: 'feature'
    )
  end

  let(:merge_request_diff) { merge_request_diffs.create!(merge_request_id: merge_request.id, project_id: project.id) }

  let!(:merge_request_diff_commit) do
    merge_request_diff_commits.create!(
      merge_request_diff_id: merge_request_diff.id,
      relative_order: 1,
      sha: Digest::SHA1.hexdigest(SecureRandom.hex) # rubocop:disable Fips/SHA1 -- needed to maintain parity with model
    )
  end

  let(:start_cursor) { [0, 0] }
  let(:end_cursor) { [merge_request_diff.id, 1] }

  let(:migration) do
    described_class.new(
      start_cursor: start_cursor,
      end_cursor: end_cursor,
      batch_table: :merge_request_diff_commits,
      batch_column: :merge_request_diff_id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: connection
    )
  end

  context 'with the table sync trigger' do
    it 'backfills merge_request_diff_commits_b5377a7a34 from merge_request_diff_commits' do
      migration.perform
      expect(merge_request_diff_commits_b5377a7a34.count).to eq merge_request_diff_commits.count
      expect(merge_request_diff_commits_b5377a7a34.first.project_id).to eq project.id
    end
  end

  context 'without the table sync trigger' do
    before do
      connection.execute('DROP TRIGGER table_sync_trigger_57c8465cd7 ON merge_request_diff_commits')
    end

    it 'backfills merge_request_diff_commits_b5377a7a34 from merge_request_diff_commits' do
      migration.perform
      expect(merge_request_diff_commits_b5377a7a34.count).to eq merge_request_diff_commits.count
      expect(merge_request_diff_commits_b5377a7a34.first.project_id).to eq project.id
    end
  end
end
