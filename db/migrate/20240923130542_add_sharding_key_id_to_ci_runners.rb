# frozen_string_literal: true

class AddShardingKeyIdToCiRunners < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'check_ci_runners_sharding_key_id_present'

  def up
    with_lock_retries do
      add_column :ci_runners, :sharding_key_id, :bigint, null: true, if_not_exists: true
    end

    add_check_constraint :ci_runners, 'sharding_key_id IS NOT NULL OR runner_type = 1', CONSTRAINT_NAME, validate: false
  end

  def down
    with_lock_retries do
      remove_column :ci_runners, :sharding_key_id, if_exists: true
    end
  end
end
