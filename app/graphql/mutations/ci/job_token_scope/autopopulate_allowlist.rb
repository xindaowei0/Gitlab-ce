# frozen_string_literal: true

module Mutations
  module Ci
    module JobTokenScope
      class AutopopulateAllowlist < BaseMutation
        graphql_name 'CiJobTokenScopeAutopopulateAllowlist'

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

          # ApplicationRecord.transaction do
          #   Ci::JobToken::ClearAutopopulatedAllowlistService.new(project.id).execute
          #   Ci::JobToken::AutopopulateAllowlistService.new(project.id).execute
          # end

          { status: "complete", errors: [] }

        rescue StandardError => error

          { status: "error", errors: [error] }
        end
      end
    end
  end
end
