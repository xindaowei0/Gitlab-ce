# frozen_string_literal: true

class ScheduleSyncIssuableStatesId < ActiveRecord::Migration[5.1]
  # Some issues and merge requests state_ids are still blank
  # this populates them.
  # Part of a bigger plan: https://gitlab.com/gitlab-org/gitlab-ce/issues/51789

  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  # 2019-05-02 gitlab.com issuable numbers
  # issues with state_id nil: ~40000
  # merge requests with state_id nil: ~200000
  #
  # Using 5000 as batch size and 120 seconds interval will give:
  # ~8 jobs for issues - taking ~16 minutes
  # ~40 jobs for merge requests - taking ~1.34 hours
  #
  BATCH_SIZE = 5000
  DELAY_INTERVAL = 120.seconds.to_i
  ISSUES_MIGRATION = 'SyncIssuesStateId'.freeze
  MERGE_REQUESTS_MIGRATION = 'SyncMergeRequestsStateId'.freeze

  disable_ddl_transaction!

  class Issue < ActiveRecord::Base
    include EachBatch

    self.table_name = 'issues'
  end

  class MergeRequest < ActiveRecord::Base
    include EachBatch

    self.table_name = 'merge_requests'
  end

  def up
    queue_background_migration_jobs_by_range_at_intervals(
      Issue.where(state_id: nil),
      ISSUES_MIGRATION,
      DELAY_INTERVAL,
      batch_size: BATCH_SIZE
    )

    queue_background_migration_jobs_by_range_at_intervals(
      MergeRequest.where(state_id: nil),
      MERGE_REQUESTS_MIGRATION,
      DELAY_INTERVAL,
      batch_size: BATCH_SIZE
    )
  end

  def down
    # No op
  end
end
