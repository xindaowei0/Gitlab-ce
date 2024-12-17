# frozen_string_literal: true

# This model stores projects for which any pipeline variables have been set.
# Its purpose is to assist in the migration process of setting pipeline variables.
# The minimum override role is set to `no_one_allowed` for projects that haven't used pipeline variables.

module Ci
  class ProjectWithPipelineVariable
    self.table_name = 'ci_projects_with_pipeline_variables'

    belongs_to :project
  end
end
