# frozen_string_literal: true

module Mutations
  module Ci
    module JobTokenScope
      class ClearAllowlistAutopopulations < BaseMutation
        graphql_name 'CiJobTokenScopeClearAllowlistAutopopulations'

        include FindsProject

        authorize :admin_project

        argument :project_path, GraphQL::Types::ID,
          required: true,
          description: 'Project in which to autopopulate the allowlist.'

        field :status,
          GraphQL::Types::String,
          null: false,
          description: "Status of the autopopulation process."

        def resolve(project_path:)
          authorized_find!(project_path)

          # Ci::JobToken::AutopopulateAllowlistService.new(project.id).execute

          { status: "complete", errors: [] }

        rescue StandardError => error

          { status: "error", errors: [error] }
        end
      end
    end
  end
end
