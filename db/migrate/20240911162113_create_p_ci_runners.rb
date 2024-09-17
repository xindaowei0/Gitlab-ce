# frozen_string_literal: true

class CreatePCiRunners < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  milestone '17.5'
  disable_ddl_transaction!

  def up
    partition_table_by_list(
      'ci_runners', 'runner_type', primary_key: %w[id runner_type],
      partitioned_table_name: 'p_ci_runners',
      partition_mappings: { instance_type: 1, group_type: 2, project_type: 3 },
      create_partitioned_table_fn: -> { create_partitioned_table }
    )
  end

  def down
    drop_partitioned_table_for('ci_runners', partitioned_table_name: 'p_ci_runners')
  end

  private

  def create_partitioned_table
    # rubocop: disable Migration/EnsureFactoryForTable -- we'll reuse the ci_runners factory once migrated
    create_table :p_ci_runners, primary_key: %i[id runner_type], options: 'PARTITION BY LIST (runner_type)' do |t|
      t.bigint :id, null: false
      t.boolean :active, null: false, default: true
      t.boolean :run_untagged, null: false, default: true
      t.boolean :locked, null: false, default: false
      t.integer :runner_type, null: false, limit: 2
      t.integer :registration_type, null: false, limit: 2, default: 0
      t.integer :creation_state, null: false, limit: 2, default: 0
      t.integer :access_level, null: false, default: 0
      t.integer :maximum_timeout
      t.bigint :creator_id
      t.float :public_projects_minutes_cost_factor, null: false, default: 1.0
      t.float :private_projects_minutes_cost_factor, null: false, default: 1.0
      t.timestamps_with_timezone null: true
      t.datetime_with_timezone :contacted_at
      t.datetime_with_timezone :token_expires_at
      t.text :name, limit: 256
      t.text :token_encrypted, limit: 69
      t.text :token, limit: 128
      t.text :description, limit: 1024
      t.text :maintainer_note, limit: 1024
      t.text :allowed_plans, array: true, null: false, default: []
      t.bigint :allowed_plan_ids, array: true, null: false, default: []
    end
    # rubocop: enable Migration/EnsureFactoryForTable
  end
end
