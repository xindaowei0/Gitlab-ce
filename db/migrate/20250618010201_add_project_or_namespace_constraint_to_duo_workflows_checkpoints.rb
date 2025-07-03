# frozen_string_literal: true

class AddProjectOrNamespaceConstraintToDuoWorkflowsCheckpoints < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.2'

  def up
    add_check_constraint :duo_workflows_checkpoints,
      '(project_id IS NOT NULL) OR (namespace_id IS NOT NULL)',
      :check_duo_workflows_checkpoints_sharding_key_is_not_null,
      validate: true
  end

  def down
    remove_check_constraint :duo_workflows_checkpoints, :check_duo_workflows_checkpoints_sharding_key_is_not_null
  end
end
