# frozen_string_literal: true

class CreateSecurityScanPartialGlasMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :security_scan_partial_glas_metadata do |t|
      t.references :security_scan, null: false, foreign_key: true, index: { unique: true }
      t.integer :scan_mode, null: false, default: 1, limit: 2
      t.timestamps_with_timezone
    end
  end
end
