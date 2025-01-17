# frozen_string_literal: true

module Clusters
  module Migration
    class CreateService
      attr_reader :cluster, :clusterable, :current_user, :configuration_project

      def initialize(cluster, clusterable:, current_user:, configuration_project: nil)
        @cluster = cluster
        @clusterable = clusterable
        @current_user = current_user
        @configuration_project = configuration_project || cluster.projects.first
      end

      def execute
        return error_response(message: 'Feature disabled') unless feature_enabled?
        return error_response(message: 'Unauthorized') unless current_user.can?(:admin_cluster, cluster)

        agent_creation_response = agent_creation_service.execute
        return agent_creation_response unless agent_creation_response.success?

        agent = agent_creation_response[:cluster_agent]

        token_creation_response = token_creation_service(agent).execute
        return token_creation_response unless token_creation_response.success?

        migration = Clusters::AgentMigration.new(
          cluster: cluster,
          agent: agent,
          project: configuration_project
        )

        if migration.save
          ServiceResponse.success(payload: { migration: migration })
        else
          error_response(message: migration.errors.full_messages)
        end
      end

      private

      def agent_creation_service
        Clusters::Agents::CreateService.new(
          configuration_project,
          current_user,
          { name: agent_name }
        )
      end

      def token_creation_service(agent)
        Clusters::AgentTokens::CreateService.new(
          agent: agent,
          current_user: current_user,
          params: { name: agent_name }
        )
      end

      def agent_name
        cluster.name.first(63).parameterize
      end

      def feature_enabled?
        Feature.enabled?(:cluster_agent_migrations, clusterable)
      end

      def error_response(message:)
        ServiceResponse.error(message: message)
      end
    end
  end
end
