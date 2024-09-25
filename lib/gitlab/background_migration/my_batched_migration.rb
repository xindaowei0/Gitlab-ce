# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class MyBatchedMigration < BatchedMigrationJob
      operation_name :update_webhooks
      scope_to ->(relation) { relation.where('recent_failures > 3', disabled_until: nil) }
      feature_category :integrations

      def perform
        each_sub_batch do |sub_batch|
          # Your action on each sub_batch
        end
      end
    end
  end
end
