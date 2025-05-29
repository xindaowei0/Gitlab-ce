# frozen_string_literal: true

class AddBuildBridgeConstraintToEnvironmentJobs < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def up
    add_multi_column_not_null_constraint :job_environments, :ci_build_id, :ci_bridge_id
  end

  def down
    remove_multi_column_not_null_constraint :job_environments, :ci_build_id, :ci_bridge_id
  end
end
