# frozen_string_literal: true

module Types
  module Organizations
    # rubocop:disable Graphql/AuthorizeTypes -- --  Ignoring defence in depth and relying on resolver authorization (that is the only entry to this type).
    class ClusterAgentType < BaseObject
      graphql_name 'OrganizationClusterAgent'

      connection_type_class Types::CountableConnectionType

      field :created_at,
        Types::TimeType,
        null: true,
        description: 'Timestamp the cluster agent was created.'

      # rubocop:disable GraphQL/ExtractType -- -- We do not want to deviate from the ClusterAgent type we are mirroring.
      field :created_by_user,
        Types::UserType,
        null: true,
        description: 'User object, containing information about the person who created the agent.'
      # rubocop:enable GraphQL/ExtractType.

      field :id, GraphQL::Types::ID,
        null: false,
        description: 'ID of the cluster agent.'

      field :name,
        GraphQL::Types::String,
        null: true,
        description: 'Name of the cluster agent.'

      field :project, Types::ProjectType,
        description: 'Project the cluster agent is associated with.',
        null: true,
        authorize: :read_project

      field :tokens,
        description: 'Tokens associated with the cluster agent.',
        null: true,
        resolver: ::Resolvers::Clusters::AgentTokensResolver

      field :updated_at,
        Types::TimeType,
        null: true,
        description: 'Timestamp the cluster agent was updated.'

      field :web_path,
        GraphQL::Types::String,
        null: true,
        description: 'Web path of the cluster agent.'

      field :connections,
        Types::Kas::AgentConnectionType.connection_type,
        null: true,
        description: 'Active connections for the cluster agent',
        complexity: 5,
        resolver: ::Resolvers::Kas::AgentConnectionsResolver

      field :activity_events,
        Types::Clusters::AgentActivityEventType.connection_type,
        null: true,
        description: 'Recent activity for the cluster agent.',
        resolver: Resolvers::Clusters::AgentActivityEventsResolver

      field :user_access_authorizations,
        Clusters::Agents::Authorizations::UserAccessType,
        null: true,
        description: 'User access config for the cluster agent.'

      def project
        Gitlab::Graphql::Loaders::BatchModelLoader.new(Project, object.project_id).find
      end

      def web_path
        ::Gitlab::Routing.url_helpers.project_cluster_agent_path(object.project, object.name)
      end
    end
    # rubocop:enable Graphql/AuthorizeTypes
  end
end

Types::Organizations::ClusterAgentType.prepend_mod
