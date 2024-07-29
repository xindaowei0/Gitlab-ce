# frozen_string_literal: true

module Clusters
  module Agents
    class CreateUrlConfigurationService
      attr_reader :agent, :current_user, :params

      def initialize(agent:, current_user:, params:)
        @agent = agent
        @current_user = current_user
        @params = params
      end

      def execute
        return error_no_permissions unless cluster_agent_permissions?
        return error_incoming_connections_disabled unless incoming_connections_enabled?
        return error_connection_mode_mismatch unless agent.connection_mode_incoming?

        config = ::Clusters::Agents::UrlConfiguration.new(
          agent: agent,
          project: project,
          created_by_user: current_user,
          url: params[:url]
        )

        if params[:client_key]
          config.client_key = params[:client_key]
          config.client_cert = params[:client_cert]
          config.ca_cert = params[:ca_cert]
          config.tls_host = params[:tls_host]
        else
          private_key = Ed25519::SigningKey.generate
          public_key = private_key.verify_key

          config.private_key = private_key.to_bytes
          config.public_key = public_key.to_bytes
        end

        if config.save
          ServiceResponse.success
        else
          ServiceResponse.error(message: config.errors.full_messages)
        end
      end

      private

      delegate :project, to: :agent

      def cluster_agent_permissions?
        current_user.can?(:admin_pipeline, project) && current_user.can?(:create_cluster, project)
      end

      def incoming_connections_enabled?
        Feature.enabled?(:cluster_agent_incoming_connections, project)
      end

      def error_incoming_connections_disabled
        ServiceResponse.error(
          message: s_('ClusterAgent|Receptive agents are disabled for this GitLab instance')
        )
      end

      def error_connection_mode_mismatch
        ServiceResponse.error(
          message: s_('ClusterAgent|URL configurations can only be created for receptive agents')
        )
      end

      def error_no_permissions
        ServiceResponse.error(
          message: s_('ClusterAgent|You have insufficient permissions to create a configuration for this agent')
        )
      end
    end
  end
end

Clusters::Agents::CreateService.prepend_mod
