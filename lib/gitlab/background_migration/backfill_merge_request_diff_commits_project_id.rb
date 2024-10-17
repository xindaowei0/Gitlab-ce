# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillMergeRequestDiffCommitsProjectId < BackfillDesiredShardingKeyJob
      operation_name :backfill_merge_request_diff_commits_project_id
      feature_category :code_review_workflow
    end
  end
end
