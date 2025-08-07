# frozen_string_literal: true

module Gitlab
  module Ci
    module Variables
      class Builder
        class Project
          include Gitlab::Utils::StrongMemoize

          def initialize(project)
            @project = project
          end

          def secret_variables(environment:, protected_ref: false, only_workload_variables: false)
            variables = @project.variables
            variables = variables.unprotected unless protected_ref
            variables = variables.for_environment(environment)

            # Filter to only allow variables marked as available to AI agents for workload pipelines
            variables = variables.where(allow_in_ai_agents: true) if only_workload_variables

            Gitlab::Ci::Variables::Collection.new(variables)
          end
        end
      end
    end
  end
end
