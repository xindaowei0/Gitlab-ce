# frozen_string_literal: true

class CreateSecurityScanProfiles < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  SECURITY_SCAN_PROFILES_NAME_NAMESPACE_TYPE_INDEX = 'index_security_scan_profiles_namespace_name_scan_type'

  def change
    create_table :security_scan_profiles do |t|
      t.bigint :namespace_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :scan_type, null: false, limit: 2
      t.boolean :gitlab_recommended, null: false, default: false
      t.text :name, null: false, limit: 255
      t.text :description, default: nil, limit: 2047

      t.index [:namespace_id, :name, :scan_type], unique: true, name: SECURITY_SCAN_PROFILES_NAME_NAMESPACE_TYPE_INDEX
    end
  end
end
