# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillIssueAssigneesNamespaceId < BackfillDesiredShardingKeyJob
      operation_name :backfill_issue_assignees_namespace_id
      feature_category :team_planning
    end
  end
end
