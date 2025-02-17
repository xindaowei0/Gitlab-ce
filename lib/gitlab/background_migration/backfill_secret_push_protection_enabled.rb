# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackfillSecretPushProtectionEnabled < BatchedMigrationJob
      operation_name :backfill_secret_push_protection_enabled # This is used as the key on collecting metrics
      # scope_to ->(relation) { relation.where(column: "value") }
      feature_category :secret_detection

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.where(secret_push_protection_enabled: nil)
                   .update_all("secret_push_protection_enabled = pre_receive_secret_detection_enabled")
        end
      end
    end
  end
end
