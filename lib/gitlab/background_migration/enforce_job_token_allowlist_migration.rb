# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class EnforceJobTokenAllowlistMigration < BatchedMigrationJob
      scope_to ->(relation) { relation.where(inbound_job_token_scope_enabled: false) }
      operation_name :update_all
      feature_category :secrets_management

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(inbound_job_token_scope_enabled: true)
        end
      end
    end
  end
end
