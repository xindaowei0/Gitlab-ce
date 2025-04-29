# frozen_string_literal: true

module Mutations
  module Ci
    module Runner
      class UnassignProject < BaseMutation
        graphql_name 'RunnerUnassignProject'

        authorize :admin_project_runners

        argument :runner_id, ::Types::GlobalIDType[::Ci::Runner],
          required: true,
          description: 'ID of the runner to assign the project to.'

        argument :id, ::Types::GlobalIDType[::Project],
          required: true,
          description: 'ID of the project to assign to the runner.'

        def ready?(**args)
          raise Gitlab::Graphql::Errors::ArgumentError, '`runner_id` is missing' unless args[:runner_id].present?
          raise Gitlab::Graphql::Errors::ArgumentError, '`id` is missing' unless args[:id].present?

          super
        end

        def resolve(**args)
          project = authorized_find!(id: args[:id])
          runner_id = GitlabSchema.parse_gid(args[:runner_id], expected_type: ::Ci::Runner).model_id
          runner_project = project.runner_projects.find_by_runner_id(runner_id)

          result = ::Ci::Runners::UnassignRunnerService.new(runner_project, current_user).execute

          { errors: result.errors }
        end
      end
    end
  end
end

Mutations::Ci::Runner::UnassignProject.prepend_mod
