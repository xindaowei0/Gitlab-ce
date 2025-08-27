# frozen_string_literal: true

class CreateVirtualRegistriesPackagesMavenCacheEntryStates < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  VERIFICATION_STATE_INDEX_NAME = "idx_vregs_pkgs_mvn_cache_entry_states_on_verification_state"
  PENDING_VERIFICATION_INDEX_NAME = "idx_vregs_pkgs_mvn_cache_entry_states_pending_verification"
  FAILED_VERIFICATION_INDEX_NAME = "idx_vregs_pkgs_mvn_cache_entry_states_failed_verification"
  NEEDS_VERIFICATION_INDEX_NAME = "idx_vregs_pkgs_mvn_cache_entry_states_needs_verification"

  def up
    create_table :virtual_registries_packages_maven_cache_entry_states do |t| # rubocop:disable Migration/EnsureFactoryForTable -- geo factory
      t.datetime_with_timezone :verification_started_at
      t.datetime_with_timezone :verification_retry_at
      t.datetime_with_timezone :verified_at
      t.bigint :upstream_id, null: false
      t.text :relative_path, null: false, limit: 1024
      t.integer :status, null: false, default: 0, limit: 2
      t.integer :verification_state, default: 0, limit: 2, null: false
      t.integer :verification_retry_count, default: 0, limit: 2, null: false
      t.binary :verification_checksum, using: 'verification_checksum::bytea'
      t.text :verification_failure, limit: 255

      t.foreign_key :virtual_registries_packages_maven_cache_entries, column: %i[upstream_id relative_path status],
        primary_key: %i[upstream_id relative_path status], on_delete: :cascade
      t.index [:upstream_id, :relative_path, :status],
        name: :idx_vregs_pkgs_mvn_cache_entry_states_on_upid_rel_path_status, unique: true

      t.index :verification_state, name: VERIFICATION_STATE_INDEX_NAME
      t.index :verified_at,
        where: "(verification_state = 0)",
        order: { verified_at: 'ASC NULLS FIRST' },
        name: PENDING_VERIFICATION_INDEX_NAME
      t.index :verification_retry_at,
        where: "(verification_state = 3)",
        order: { verification_retry_at: 'ASC NULLS FIRST' },
        name: FAILED_VERIFICATION_INDEX_NAME
      t.index :verification_state,
        where: "(verification_state = 0 OR verification_state = 3)",
        name: NEEDS_VERIFICATION_INDEX_NAME
    end
  end

  def down
    drop_table :virtual_registries_packages_maven_cache_entry_states
  end
end
