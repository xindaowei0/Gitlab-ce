# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillIssuesDatesWithWorkItemDatesSources < BatchedMigrationJob
      operation_name :backfill_issues_dates_with_work_item_dates_source
      feature_category :team_planning

      def perform
        each_sub_batch do |sub_batch|
          WorkItem.update_all([
            "(start_date, due_date) = (?)",
            sub_batch
              .select(:start_date, :due_date)
              .where('"work_item_dates_sources"."issue_id" = "issues"."id"')
          ])
        end
      end
    end
  end
end
