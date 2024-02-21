# frozen_string_literal: true

module Integrations
  module SlackInstallation
    class InstanceService < BaseService
      def initialize(current_user:, params:)
        @redirect_uri = slack_auth_admin_application_settings_slack_url
        @installation_alias = '_gitlab-instance'

        super(current_user: current_user, params: params)
      end

      private

      def authorized?
        current_user.can_admin_all_resources?
      end

      def find_or_create_integration!
        GitlabSlackApplication.for_instance.first_or_create!
      end
    end
  end
end
