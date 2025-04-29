# frozen_string_literal: true

module Mutations
  module Ci
    module Runner
      class AssignProject < BaseMutation
        graphql_name 'RunnerAssignProject'

        authorize :create_runner

        argument :runner_id, ::Types::GlobalIDType[::Ci::Runner],
          required: true,
          description: 'ID of the runner to assign the project to.'

        argument :id, ::Types::GlobalIDType[::Project],
          required: true,
          description: 'ID of the project to assign to the runner.'

        field :runner,
          ::Types::Ci::RunnerType,
          null: true,
          description: 'Runner after mutation.'

        def ready?(**args)
          raise Gitlab::Graphql::Errors::ArgumentError, '`runner_id` is missing' unless args[:runner_id].present?
          raise Gitlab::Graphql::Errors::ArgumentError, '`id` is missing' unless args[:id].present?

          super
        end

        def resolve(**args)
          accessible(args)
          result = ::Ci::Runners::AssignRunnerService.new(args[:runner], args[:project], current_user).execute

          response = { runner: args[:runner], errors: [] }
          unless result.success?
            response[:runner] = nil
            response[:errors] = result.errors unless result.success?
          end

          response
        end

        def accessible(args)
          args[:project] = authorized_find!(id: args[:id])
          args[:runner] = Gitlab::Graphql::Lazy.force(find_object(id: args[:runner_id]))
          authenticate_enable_runner!(args[:runner])
        end

        def authenticate_enable_runner!(runner)
          raise_resource_not_available_error!("Runner is a group runner") if runner.group_type?

          return if current_user.can_admin_all_resources?

          raise_resource_not_available_error!("Runner is locked") if runner.locked?
        end
      end
    end
  end
end

Mutations::Ci::Runner::AssignProject.prepend_mod
