# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class DeleteOrphanedGroups < BatchedMigrationJob
      operation_name :delete_all
      feature_category :groups_and_projects

      scope_to ->(relation) do
        relation.where.not(parent_id: nil)
          .joins("LEFT JOIN namespaces AS parent ON namespaces.parent_id = parent.id")
          .where(parent: { id: nil })
      end

      def perform
        each_sub_batch(&:delete_all)
      end
    end
  end
end
