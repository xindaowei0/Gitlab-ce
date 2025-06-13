# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillSentNotificationsAfterPartition < BatchedMigrationJob
      operation_name :insert_batch # This is used as the key on collecting metrics
      feature_category :team_planning

      def perform
        each_sub_batch do |sub_batch|
          connection.execute(build_query(sub_batch))
        end
      end

      private

      # rubocop:disable Metrics/MethodLength -- Better visibility for query
      def build_query(scope)
        records_query = scope.SELECT(
          <<~SQL
            id,
            (
              coalesce(
              (case
                when exists (SELECT 1 FROM projects WHERE id = sent_notifications.project_id) then (SELECT project_namespace_id FROM projects WHERE projects.id = sent_notifications.project_id)
                when noteable_type  = 'MergeRequest' then (SELECT project_namespace_id FROM projects WHERE projects.id = (SELECT project_id FROM merge_requests WHERE sent_notifications.noteable_id = merge_requests.id LIMIT 1) LIMIT 1)
                -- These 2 need to pull namespace_id FROM the noteable
                when noteable_type  = 'DesignManagement::Design' then (SELECT namespace_id FROM design_management_designs WHERE design_management_designs.id = sent_notifications.noteable_id LIMIT 1)
                when noteable_type  = 'Issue' then (SELECT namespace_id FROM issues WHERE issues.id = sent_notifications.noteable_id LIMIT 1)
                -- Epics pull in group_id
                when noteable_type  = 'Epic' then (SELECT group_id FROM epics WHERE epics.id = sent_notifications.noteable_id LIMIT 1)
                -- Commits pull namespace_id FROM the project of the note
                when noteable_type  = 'Commit' then (SELECT project_namespace_id FROM projects WHERE projects.id = sent_notifications.project_id LIMIT 1)
              else
                -1
              end
            ), -1)) as namespace_id_to_set
          SQL
        )

        <<~SQL
          with records AS (
            #{records_query.to_sql}
          ), inserted_rows as (
            -- updating records with the located namespace_id_to_set value
            UPDATE sent_notifications SET namespace_id = namespace_id_to_set FROM records WHERE records.id=notes.id and namespace_id_to_set <> -1
          ), deleted_rows as (
            -- deleting the records WHERE we couldn't find the namespace id
            DELETE FROM notes WHERE id IN (SELECT id FROM records WHERE namespace_id_to_set = -1)
          )
          SELECT 1
        SQL
      end
      # rubocop:enable Metrics/MethodLength
    end
  end
end

# case noteable
#     when DesignManagement::Design, Issue
#       noteable.namespace_id
#     when MergeRequest, ProjectSnippet
#       noteable.project.project_namespace_id
#     when Commit
#       project&.project_namespace_id
#     when WikiPage::Meta
#       noteable.namespace_id || noteable.project.project_namespace_id

#       case noteable
#       when Epic
#         noteable.group_id
#       else
#         super
#       end
