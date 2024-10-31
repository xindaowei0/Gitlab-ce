# frozen_string_literal: true

class CreateCiInstanceRunnerMonthlyUsages < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    create_table :ci_instance_runner_monthly_usages do |t|
      t.references :runner, foreign_key: { to_table: :ci_runners, on_delete: :nullify }
      t.date :date, null: false
      t.integer :duration, null: false, default: 0
      t.decimal :amount_used, precision: 10, scale: 2
      t.bigint :project_id
      t.bigint :namespace_id

      t.timestamps null: false
    end

    add_index :ci_instance_runner_monthly_usages, [:namespace_id, :date],
      name: 'index_ci_instance_runner_monthly_usages_on_namespace_and_date'
    add_index :ci_instance_runner_monthly_usages, [:runner_id, :date],
      name: 'index_ci_instance_runner_monthly_usages_on_runner_and_date'
    add_index :ci_instance_runner_monthly_usages, [:project_id, :date],
      name: 'index_ci_instance_runner_monthly_usages_on_project_and_date'
  end
end
