# frozen_string_literal: true

class AddEnvironmentJobsDeploymentIdFk < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :job_environments, :deployments, column: :deployment_id
  end

  def down
    with_lock_retries do
      remove_foreign_key :job_environments, :deployments, column: :deployment_id
    end
  end
end
