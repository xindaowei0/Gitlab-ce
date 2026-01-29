# frozen_string_literal: true

class CreateCiRunnerControllerRunnerLevelScopings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.9'

  def change
    create_table :ci_runner_controller_runner_level_scopings do |t|
      t.references :runner_controller, null: false,
        foreign_key: { to_table: :ci_runner_controllers, on_delete: :cascade },
        index: { name: 'index_ci_rc_runner_level_scopings_on_runner_controller_id' }

      t.bigint :runner_id, null: false, index: { name: 'index_ci_rc_runner_level_scopings_on_runner_id' }

      t.timestamps_with_timezone null: false
    end

    add_index :ci_runner_controller_runner_level_scopings,
      [:runner_controller_id, :runner_id],
      unique: true, name: 'index_ci_rc_runner_level_scopings_on_controller_and_runner_id'
  end
end
