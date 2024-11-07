# frozen_string_literal: true

module Types
  module Ci
    module JobTokenScope
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is handled by parent class
      class LinkType < BaseObject
        graphql_name 'CiJobTokenScopeLink'
        description 'Represents an allowlist entry for the CI_JOB_TOKEN'

        field :source_project,
          Types::ProjectType,
          null: false,
          description: 'Project that the CI job token scope belongs to.'

        field :target,
          Ci::JobTokenScope::TargetType,
          null: true,
          description: 'Group or project to be added to the CI job token scope.'

        field :direction,
          GraphQL::Types::String,
          null: true,
          description: 'Direction of access, which defaults to INBOUND.'

        field :job_token_policies,
          [Types::Ci::JobTokenScope::PoliciesEnum],
          null: true,
          description: 'List of policies added to the CI job token scope.',
          alpha: { milestone: '17.5' }

        field :added_by,
          Types::UserType,
          null: true,
          description: 'User that created the CI job token scope.'

        field :created_at,
          Types::TimeType,
          null: false,
          description: 'Timestamp the CI job token scope was created.'

        def source_project
          Gitlab::Graphql::Loaders::BatchModelLoader.new(Project, object.source_project_id).find
        end

        def target
          case object
          when ::Ci::JobToken::ProjectScopeLink
            Gitlab::Graphql::Loaders::BatchModelLoader.new(Project, object.target_project_id).find
          when ::Ci::JobToken::GroupScopeLink
            Gitlab::Graphql::Loaders::BatchModelLoader.new(Group, object.target_group_id).find
          end
        end

        def direction
          return unless object.is_a?(::Ci::JobToken::ProjectScopeLink)

          object.direction
        end
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
