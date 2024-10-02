# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillIssuesCorrectWorkItemTypeId < BatchedMigrationJob
      operation_name :update_issues_correct_work_item_type_id
      feature_category :team_planning

      def perform
        each_sub_batch do |sub_batch|
          first, last = sub_batch.pick(Arel.sql('min(id), max(id)'))

          connection.execute(
            <<~SQL
              UPDATE
                "issues"
              SET "correct_work_item_type_id" = "work_item_types"."correct_id"
              FROM
                "work_item_types"
              WHERE
                "issues"."work_item_type_id" = "work_item_types"."id"
                AND "issues"."id" BETWEEN #{first}
                AND #{last}
            SQL
          )
        end
      end
    end
  end
end
