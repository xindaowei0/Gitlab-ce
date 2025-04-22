# frozen_string_literal: true

namespace :ci do
  namespace :project_cicd_settings do
    desc "ProjectCiCdSettings | PipelineVariablesMinimumOverrideRole | Update to no_one_allowed"
    task update_pipeline_variables_minimum_override_role do
      only_group_ids = ENV['ONLY_GROUP_IDS']

      require_relative '../../../app/services/ci/update_pipeline_variables_minimum_override_role'

      task = ::Ci::UpdatePipelineVariablesMinimumOverrideRole.new(only_group_ids: only_group_ids)

      task.execute
    end
  end
end