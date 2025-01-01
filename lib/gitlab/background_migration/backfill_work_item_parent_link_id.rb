# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillWorkItemParentLinkId < BatchedMigrationJob
      operation_name :backfill_work_item_parent_link
      feature_category :team_planning

      class Epic < ApplicationRecord
        self.table_name = 'epics'
        self.inheritance_column = :_type_disabled
      end

      class WorkItemParentLink < ApplicationRecord
        self.table_name = 'work_item_parent_links'
        self.inheritance_column = :_type_disabled
      end

      class Issue < ApplicationRecord
        self.table_name = 'issues'
        self.inheritance_column = :_type_disabled
      end

      def perform
        each_sub_batch do |sub_batch|
          backfill_work_item_parent_links(sub_batch)
        end
      end

      private

      def backfill_work_item_parent_links(sub_batch)
        Epic.transaction do
          # collect the parents/children issue pairs corresponding to epics in the sub_batch that
          # have a parent_id set indicating they are part of a parent/child relationship
          # but do NOT have a work_item_parent_link_id set
          parents_and_children = sub_batch
            .joins("INNER JOIN epics parent_epics ON epics.parent_id = parent_epics.id")
            .joins("INNER JOIN issues child_issues ON epics.issue_id = child_issues.id")
            .joins("INNER JOIN issues parent_issues ON parent_epics.issue_id = parent_issues.id")
            .joins("INNER JOIN namespaces ON epics.group_id = namespaces.id")
            .select(
              "child_issues.id AS child_id, " \
                "parent_issues.id AS parent_id, " \
                "namespaces.id AS namespace_id"
            ).lock!("FOR UPDATE").load

          # loop through these pairings and either
          # find the WorkItemParentLink record if it already exists
          # or if it does not exist write a new one reflecting this relationship
          parents_and_children.each do |record|
            link = WorkItemParentLink.find_or_create_by!(
              work_item_id: record["child_id"],
              work_item_parent_id: record["parent_id"]
            ) do |new_link|
              timestamp = Time.current
              new_link.relative_position = 0 # Default value; clarify meaning
              new_link.namespace_id = record["namespace_id"]
              new_link.created_at = timestamp
              new_link.updated_at = timestamp
            end

            update_epic_with_link(record["child_id"], link.id)
          end
        end
      end

      def update_epic_with_link(epic_issue_id, link_id)
        # Find the Epic that is the child of the relationship pair
        # backfill it's work_item_parent_link_id
        Epic.where(issue_id: epic_issue_id).update_all(work_item_parent_link_id: link_id)
      end
    end
  end
end
