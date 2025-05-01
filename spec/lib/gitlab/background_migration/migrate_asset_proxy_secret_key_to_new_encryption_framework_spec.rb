# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::MigrateAssetProxySecretKeyToNewEncryptionFramework, feature_category: :cell do
  let(:table_name) { :application_settings }
  let(:batch_column) { :id }
  let(:sub_batch_size) { 1 }
  let(:migration) do
    described_class.new(
      start_id: 1, end_id: 10,
      batch_table: table_name, batch_column: batch_column,
      sub_batch_size: sub_batch_size,
      pause_ms: 2,
      connection: ApplicationRecord.connection
    )
  end

  subject(:perform_migration) do
    migration.perform
  end

  before do
    application_settings_with_attr_encrypted = Class.new(ApplicationRecord) do
      include Gitlab::EncryptedAttribute

      self.table_name = 'application_settings'

      attr_encrypted :asset_proxy_secret_key,
        mode: :per_attribute_iv,
        key: :db_key_base_truncated,
        algorithm: 'aes-256-cbc',
        insecure_mode: true
    end

    application_settings_with_migrate_to_encrypts = Class.new(ApplicationRecord) do
      include Gitlab::EncryptedAttribute

      self.table_name = 'application_settings'

      migrate_to_encrypts :asset_proxy_secret_key,
        mode: :per_attribute_iv,
        key: :db_key_base_truncated,
        algorithm: 'aes-256-cbc',
        insecure_mode: true
    end

    stub_const('ApplicationSettingWithAttrEncrypted', application_settings_with_attr_encrypted)
    stub_const('ApplicationSettingWithMigrateToEncrypts', application_settings_with_migrate_to_encrypts)

    ApplicationSettingWithAttrEncrypted.create!(id: 1, asset_proxy_secret_key: 'foo')
  end

  it "changes unknown deployment_types based on URL" do
    as_record_before_migration = ApplicationSettingWithAttrEncrypted.first
    expect(as_record_before_migration.asset_proxy_secret_key).to eq('foo')
    expect(as_record_before_migration.encrypted_asset_proxy_secret_key).to be_present
    expect(as_record_before_migration.encrypted_asset_proxy_secret_key_iv).to be_present
    expect(as_record_before_migration.tmp_asset_proxy_secret_key).to be_nil

    perform_migration

    as_record_with_migrate_to_encrypts_after_migration = ApplicationSettingWithMigrateToEncrypts.first

    expect(as_record_with_migrate_to_encrypts_after_migration.asset_proxy_secret_key).to eq('foo')
    expect(as_record_with_migrate_to_encrypts_after_migration.encrypted_asset_proxy_secret_key).to be_nil
    expect(as_record_with_migrate_to_encrypts_after_migration.encrypted_asset_proxy_secret_key_iv).to be_nil
    expect(as_record_with_migrate_to_encrypts_after_migration.tmp_asset_proxy_secret_key).to eq('foo')
  end
end
