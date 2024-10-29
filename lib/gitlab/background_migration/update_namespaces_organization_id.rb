# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class UpdateNamespacesOrganizationId < BatchedMigrationJob
      operation_name :update
      feature_category :cell

      def perform
        each_sub_batch(
          batching_scope: ->(relation) { relation.where(organization_id: nil) }
        ) do |sub_batch|
          Namespace.where(id: sub_batch).update_all(
            organization_id: Organizations::Organization::DEFAULT_ORGANIZATION_ID
          )
        end
      end
    end
  end
end
