# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillPartitionedMergeRequestDiffCommits, feature_category: :database do
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:merge_requests) { table(:merge_requests) }
  let(:merge_request_diffs) { table(:merge_request_diffs) }
  let(:merge_request_diff_commits) { table(:merge_request_diff_commits) }

  let(:namespace) { namespaces.create!(name: 'test', path: 'test') }
  let(:project) { projects.create!(namespace_id: namespace.id, name: 'test', path: 'test') }
  let(:merge_request) { merge_requests.create!(target_project_id: project.id, target_branch: 'main', source_branch: 'feature') }
  let(:merge_request_diff) { merge_request_diffs.create!(merge_request_id: merge_request.id) }

  let!(:merge_request_diff_commit) do
    merge_request_diff_commits.create!(
      merge_request_diff_id: merge_request_diff.id,
      sha: Digest::SHA1.hexdigest(SecureRandom.hex)
    )
  end

  let(:start_cursor) { Gitlab::Database::Cursor.new(merge_request_diff_id: 0, relative_order: 0) }
  let(:end_cursor) { Gitlab::Database::Cursor.new(merge_request_diff_id: 0, relative_order: 0) }

  let(:migration) do
    described_class.new(
      start_cursor:, end_cursor:, batch_table:, batch_column:, sub_batch_size:, pause_ms:,
      connection:, job_arguments: [], sub_batch_exception: nil

    start_id: merge_request_diff_commits.minimum(:id),
      end_id: merge_request_diff_commits.maximum(:id),
      batch_table: :merge_request_diff_commits,
      batch_column: :id,
      sub_batch_size: 1000,
      pause_ms: 0,
      connection: ActiveRecord::Base.connection
    )
  end

end
