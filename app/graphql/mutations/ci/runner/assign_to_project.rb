# frozen_string_literal: true

module Mutations
  module Ci
    module Runner
      class AssignToProject < BaseMutation
        graphql_name 'RunnerAssignToProject'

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
          response = ::Ci::Runners::AssignRunnerService.new(runner, project, current_user).execute

          if response.success?
            { errors: [] }
          else
            { errors: [response.message] + (runner.errors.messages[:assign_to] || []) }
          end
        end
      end
    end
  end
end
