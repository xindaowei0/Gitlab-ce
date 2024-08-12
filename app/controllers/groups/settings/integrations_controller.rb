# frozen_string_literal: true

module Groups
  module Settings
    class IntegrationsController < Groups::ApplicationController
      include ::Integrations::Actions

      before_action :authorize_admin_integrations!

      feature_category :integrations

      layout 'group_settings'

      def index
        @integrations = all_integrations.sort_by(&:title)
      end

      def edit
        @default_integration = Integration.default_integration(integration.type, group)

        super
      end

      private

      def all_integrations
        if Feature.enabled?(:integrations_refactor_instance_group_finding_methods) # rubocop:disable Gitlab/FeatureFlagWithoutActor -- must be global
          Integration.find_or_initialize_all_group_integrations(group)
        else
          Integration.find_or_initialize_all_non_project_specific(Integration.for_group(group))
        end
      end

      def find_or_initialize_non_project_specific_integration(name)
        if Feature.enabled?(:integrations_refactor_instance_group_finding_methods) # rubocop:disable Gitlab/FeatureFlagWithoutActor -- must be global
          Integration.find_or_initialize_group_integration(name, group_id: group.id)
        else
          Integration.find_or_initialize_non_project_specific_integration(name, group_id: group.id)
        end
      end
    end
  end
end
