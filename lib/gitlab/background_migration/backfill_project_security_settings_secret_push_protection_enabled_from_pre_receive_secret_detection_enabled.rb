# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackfillProjectSecuritySettingsSecretPushProtectionEnabled < BatchedMigrationJob
      operation_name :backfill_project_security_settings_secret_push_protection_enabled 
      # scope_to ->(relation) { relation.where(column: "value") }
      feature_category :secret_detection

      def perform
        each_sub_batch do |sub_batch|
          ProjectSecuritySetting.where(id: sub_batch.pluck(:id))
                                .update_all('secret_push_protection_enabled = pre_receive_secret_detection_enabled')
        end
      end
    end
  end
end
