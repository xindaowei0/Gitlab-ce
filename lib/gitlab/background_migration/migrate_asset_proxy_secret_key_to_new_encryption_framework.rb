# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class MigrateAssetProxySecretKeyToNewEncryptionFramework < BatchedMigrationJob
      operation_name :migrate_asset_proxy_secret_key_to_new_encryption_framework
      feature_category :cell

      # Class that is imitating ApplicationSetting
      class ApplicationSetting < ::ApplicationRecord
        include Gitlab::EncryptedAttribute

        migrate_to_encrypts :asset_proxy_secret_key,
          mode: :per_attribute_iv,
          key: :db_key_base_truncated,
          algorithm: 'aes-256-cbc',
          insecure_mode: true
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |application_setting|
            application_setting =
              Gitlab::BackgroundMigration::MigrateAssetProxySecretKeyToNewEncryptionFramework::ApplicationSetting
              .find(application_setting.id)
            next if application_setting.tmp_asset_proxy_secret_key.present?
            next if application_setting.encrypted_asset_proxy_secret_key.blank?

            application_setting.asset_proxy_secret_key = application_setting.attr_encrypted_asset_proxy_secret_key
            application_setting.save!
          end
        end
      end
    end
  end
end
