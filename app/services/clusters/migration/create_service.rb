# frozen_string_literal: true

module Clusters
  module Migration
    class CreateService
      attr_reader :cluster, :clusterable, :current_user, :configuration_project, :agent_name

      def initialize(cluster, clusterable:, current_user:, configuration_project_id:, agent_name:)
        @cluster = cluster
        @clusterable = clusterable
        @current_user = current_user
        @configuration_project = find_configuration_project(configuration_project_id)
        @agent_name = agent_name
      end

      def execute
        return error_response(message: _('Feature disabled')) unless feature_enabled?
        return error_response(message: _('Unauthorized')) unless current_user.can?(:admin_cluster, cluster)

        unless configuration_project.present?
          return error_response(message: s_('ClusterIntegration|Invalid configuration project'))
        end

        return error_response(message: s_('ClusterIntegration|Agent name is required')) unless agent_name.present?

        agent_creation_response = agent_creation_service.execute
        return agent_creation_response unless agent_creation_response.success?

        agent = agent_creation_response[:cluster_agent]

        token_creation_response = token_creation_service(agent).execute
        return token_creation_response unless token_creation_response.success?

        migration = Clusters::AgentMigration.new(
          cluster: cluster,
          agent: agent,
          project: configuration_project,
          agent_name: agent_name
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

      def find_configuration_project(project_id)
        return ::Project.find_by_id(project_id) if cluster.instance_type?

        # User permissions for this project are checked in Agents::CreateService
        clusterable.root_ancestor.all_projects.find_by_id(project_id)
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
