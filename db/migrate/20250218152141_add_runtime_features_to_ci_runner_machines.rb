# frozen_string_literal: true

class AddRuntimeFeaturesToCiRunnerMachines < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :ci_runner_machines, :runtime_features, :jsonb, default: {}
  end
end
