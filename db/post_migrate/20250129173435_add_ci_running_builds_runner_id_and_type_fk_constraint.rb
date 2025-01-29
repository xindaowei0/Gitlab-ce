# frozen_string_literal: true

class AddCiRunningBuildsRunnerIdAndTypeFkConstraint < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  def change
    add_concurrent_foreign_key :ci_running_builds, :ci_runners_e59bb2812d,
      column: %i[runner_id runner_type], target_column: %i[id runner_type], on_delete: :cascade
  end
end
