# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillWorkItemTypeDefinitionIdOnIssues < BatchedMigrationJob
      operation_name :backfill_work_item_type_definition_id_on_issues
      scope_to ->(relation) { relation.where(work_item_type_definition_id: 0) }
      feature_category :team_planning

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.include(:work_item_type)
            .joins("INNER JOIN work_item_type_definitions ON work_item_type_definitions.base_type = work_item_types.base_type")
            .update_all("issues.work_item_type_definition_id = work_item_type_definitions.id")
        end
      end

    end
  end
end
