# frozen_string_literal: true

class CreateTerraformStateVersionStates < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :terraform_state_version_states, id: false do |t| # rubocop:disable Migration/EnsureFactoryForTable -- False positive
      t.datetime_with_timezone :verification_started_at
      t.datetime_with_timezone :verification_retry_at
      t.datetime_with_timezone :verified_at
      t.bigint :terraform_state_version_id, null: false, primary_key: true

      t.integer :verification_state, default: 0, limit: 2, null: false
      t.integer :verification_retry_count, default: 0, limit: 2

      t.binary :verification_checksum, using: 'verification_checksum::bytea'
      t.text :verification_failure, limit: 255

      t.index :verification_state, name: 'index_terraform_state_version_states_on_verification_state'
      t.index :verified_at,
        where: "(verification_state = 0)",
        order: { verified_at: 'ASC NULLS FIRST' },
        name: 'index_terraform_state_version_states_pending_verification'
      t.index :verification_retry_at,
        where: "(verification_state = 3)",
        order: { verification_retry_at: 'ASC NULLS FIRST' },
        name: 'index_terraform_state_version_states_failed_verification'
      t.index :verification_state,
        where: "(verification_state = 0 OR verification_state = 3)",
        name: 'index_terraform_state_version_states_needs_verification'
    end
  end
end
