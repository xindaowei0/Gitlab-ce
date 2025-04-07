# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # The goal of this migration is to set `pipeline_variables_minimum_override_role` to `no_one_allowed`
    # where project is not using pipeline variables
    class UpdateProjectCiCdSettingsSetPipelineVariablesMinimumOverrideRole < BatchedMigrationJob
      operation_name :update_project_ci_cd_settings_with_no_one_allowed_role
      feature_category :ci_variables

      NO_ONE_ALLOWED_ROLE = 1

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .joins('LEFT OUTER JOIN project_with_pipeline_variables pwpv
                    ON pwpv.project_id = project_ci_cd_settings.project_id')
            .where(pwpv: { project_id: nil })
            .update_all(pipeline_variables_minimum_override_role: NO_ONE_ALLOWED_ROLE)
        end
      end
    end
  end
end
