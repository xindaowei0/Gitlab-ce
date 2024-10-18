# frozen_string_literal: true

module Groups
  module Settings
    class IntegrationsController < Groups::ApplicationController
      include ::Integrations::Actions

      before_action :authorize_admin_integrations!

      feature_category :integrations

      layout 'group_settings'

      # TODO check API - ah, this is being added in https://gitlab.com/gitlab-org/gitlab/-/merge_requests/148283
      # which uses the method we're adding
      def index
        @integrations = group.find_or_initialize_all_integrations.sort_by(&:title)
      end

      def edit
        @default_integration = Integration.default_integration(integration.type, group)

        super
      end

      private

      def find_or_initialize_non_project_specific_integration(name)
        group.find_or_initialize_integration(name)
      end
    end
  end
end
