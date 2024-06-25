# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class FixSyncedEpicWorkItemParentLinks < BatchedMigrationJob
      operation_name :fix_synced_epic_work_item_parent_links
      feature_category :team_planning

      class EpicIssues < ApplicationRecord
        self.table_name = 'epic_issues'
        self.inheritance_column = :_type_disabled
      end

      class WorkItemParentLinks < ApplicationRecord
        self.table_name = 'work_item_parent_links'
        self.inheritance_column = :_type_disabled
      end

      def perform
        each_sub_batch do |sub_batch|
          EpicIssues.transaction do
            work_item_parent_link_ids_to_delete = orphaned_work_item_parent_link_ids(sub_batch)
            work_item_parent_links_to_create = missing_work_item_parent_links(sub_batch)

            if work_item_parent_link_ids_to_delete.any?
              WorkItemParentLinks.where(id: work_item_parent_link_ids_to_delete).delete_all
            end

            WorkItemParentLinks.insert_all(work_item_parent_links_to_create) if work_item_parent_links_to_create.any?
          end
        end
      end

      def missing_work_item_parent_links(sub_batch)
        missing_parent_links = EpicIssues
            .select('issues.id as issue_id', 'issues.namespace_id', 'epics.issue_id as work_item_parent_id')
            .joins("LEFT JOIN work_item_parent_links ON (epic_issues.issue_id = work_item_parent_links.work_item_id)")
            .joins('LEFT JOIN epics ON (epic_issues.epic_id = epics.id)')
            .joins("JOIN issues ON (issues.id = epic_issues.issue_id)")
            .where(epic_id: sub_batch.select(:id))
            .where(work_item_parent_links: { id: nil })

        missing_parent_links.map do |record|
          {
            work_item_parent_id: record.work_item_parent_id,
            work_item_id: record.issue_id,
            namespace_id: record.namespace_id
          }
        end
      end

      def orphaned_work_item_parent_link_ids(sub_batch)
        WorkItemParentLinks.where(work_item_parent_id: sub_batch.select(:issue_id))
          .joins("LEFT JOIN epic_issues ON (work_item_parent_links.work_item_id = epic_issues.issue_id)")
          .where(epic_issues: { id: nil }).pluck(:id)
      end
    end
  end
end
