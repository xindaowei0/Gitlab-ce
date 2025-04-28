# frozen_string_literal: true

module Mutations
  module Ci
    module Runner
      class UnassignFromProject < BaseMutation
        graphql_name 'RunnerUnassignFromProject'

        authorize :update_runner

        argument :runner_id, ::Types::GlobalIDType[::Ci::Runner],
          required: true,
          description: 'Runner ID to assign to project (valid only for project runner).'

        argument :project_path, GraphQL::Types::ID,
          required: true,
          description: 'Path of the project that the runner is assigned to.'

        def resolve(project_path:, runner_id:)
          runner = authorized_find!(id: runner_id)
          project = Project.find_by_full_path(project_path)
          runner_project = project.runner_projects.find_by_runner_id(runner.id)

          response = ::Ci::Runners::UnassignRunnerService.new(runner_project, current_user).execute

          if response.success?
            { errors: [] }
          else
            { errors: ['Failed to unassign'] }
          end
        end
      end
    end
  end
end
