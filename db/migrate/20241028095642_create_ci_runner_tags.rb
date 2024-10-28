# frozen_string_literal: true

class CreateCiRunnerTags < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  TABLE_NAME = :ci_runner_tags
  CONSTRAINT_NAME = 'check_sharding_key_id_nullness'

  OPTIONS = {
    if_not_exists: true,
    options: 'PARTITION BY LIST (runner_type)',
    primary_key: %w[id runner_type]
  }

  def up
    create_table(TABLE_NAME, **OPTIONS) do |t|
      t.bigserial :id, null: false
      t.bigint :tag_id, null: false
      t.bigint :runner_id, null: false
      t.bigint :sharding_key_id, null: true
      t.integer :runner_type, null: false, limit: 2

      t.index [:tag_id, :runner_id, :runner_type], unique: true
      t.index [:runner_id, :runner_type]
      t.index [:runner_type, :sharding_key_id]
    end

    add_check_constraint TABLE_NAME,
      '(runner_type = 1 AND sharding_key_id IS NULL) OR (runner_type <> 1 AND sharding_key_id IS NOT NULL)',
      CONSTRAINT_NAME
  end

  def down
    drop_table(TABLE_NAME)
  end
end
