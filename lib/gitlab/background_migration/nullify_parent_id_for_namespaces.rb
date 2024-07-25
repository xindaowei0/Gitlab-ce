# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class NullifyParentIdForNamespaces < BatchedMigrationJob
      scope_to ->(relation) do
        relation.where.not(parent_id: nil)
          .joins("LEFT JOIN namespaces AS parent ON namespaces.parent_id = parent.id")
          .where(parent: { id: nil })
      end

      operation_name :update_all
      feature_category :groups_and_projects

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(parent_id: nil)
        end
      end
    end
  end
end
