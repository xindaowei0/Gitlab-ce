# frozen_string_literal: true

class AddCiBuildIdToDeploymentApprovals < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  disable_ddl_transaction!

  def up
    add_column :deployment_approvals, :ci_build_id, :bigint

    add_multi_column_not_null_constraint(
      :deployment_approvals,
      :deployment_id,
      :ci_build_id
    )
  end

  def down
    return unless column_exists?(:deployment_approvals, :ci_build_id)

    remove_multi_column_not_null_constraint(
      :deployment_approvals,
      :deployment_id,
      :ci_build_id
    )
    remove_column :deployment_approvals, :ci_build_id
  end
end
