# frozen_string_literal: true

class RemoveDeploymentIdNotNullConstraintFromDeploymentApprovals < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def up
    change_column_null :deployment_approvals, :deployment_id, true
  end

  def down
    change_column_null :deployment_approvals, :deployment_id, false
  end
end
