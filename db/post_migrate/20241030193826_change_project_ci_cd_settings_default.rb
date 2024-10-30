# frozen_string_literal: true

class ChangeProjectCiCdSettingsDefault < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  MAINTAINER_ROLE = 3
  NO_ONE_ALLOWED_ROLE = 1

  def change
    change_column_default :project_ci_cd_settings, :pipeline_variables_minimum_override_role, from: MAINTAINER_ROLE,
      to: NO_ONE_ALLOWED_ROLE
    change_column_default :project_ci_cd_settings, :restrict_user_defined_variables, from: false, to: true
  end
end
