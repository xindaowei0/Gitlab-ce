# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # Backfills the work_item_current_statuses table with system-defined statuses based on issue state
    # - If issue state_id = 1 (opened), backfills default_open_status_id (1) from system_defined/lifecycle.rb
    # - If issue state_id = 2 (closed), backfills default_closed_status_id (3) from system_defined/lifecycle.rb
    class BackfillWorkItemsStatusData < BatchedMigrationJob
      operation_name :backfill_work_items_status_data
      feature_category :team_planning

      # This is defined in WorkItems::Statuses::SystemDefined::Lifecycle::ITEMS
      DEFAULT_OPEN_STATUS_ID = 1
      DEFAULT_CLOSED_STATUS_ID = 3

      class WorkItemCurrentStatus < ApplicationRecord
        self.table_name = 'work_item_current_statuses'
      end

      def perform
        each_sub_batch do |relation|
          issues = relation.select(:id, :namespace_id, :state_id)

          # Skip if no issues found
          next if issues.empty?

          open_issues, closed_issues = issues.partition { |issue| issue.state_id == 1 }

          # Process open issues (state_id = 1)
          process_issues(open_issues, DEFAULT_OPEN_STATUS_ID) if open_issues.any?

          # Process closed issues (state_id = 2)
          process_issues(closed_issues, DEFAULT_CLOSED_STATUS_ID) if closed_issues.any?
        end
      end

      private

      def process_issues(issues, status_id)
        # Prepare records for upsert
        records = issues.map do |issue|
          {
            work_item_id: issue.id,
            namespace_id: issue.namespace_id,
            system_defined_status_id: status_id,
            updated_at: Time.current
          }
        end

        return if records.empty?

        # Use upsert_all to ensure idempotence
        WorkItemCurrentStatus.upsert_all(
          records,
          unique_by: :work_item_id
        )
      end
    end
  end
end
