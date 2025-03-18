# frozen_string_literal: true

class AddProtectedEnvironmentDeployAccessLevelsProtectedEnvironmentProjectIdNotNull < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :protected_environment_deploy_access_levels, :protected_environment_project_id
  end

  def down
    remove_not_null_constraint :protected_environment_deploy_access_levels, :protected_environment_project_id
  end
end
