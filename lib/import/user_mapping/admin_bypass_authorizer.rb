# frozen_string_literal: true

module Import
  module UserMapping
    class AdminBypassAuthorizer
      def initialize(user)
        @user = user
      end

      def allowed?
        return false unless user
        return false unless Feature.enabled?(:importer_user_mapping_allow_bypass_of_confirmation, user)

        ::Gitlab::CurrentSettings.allow_bypass_placeholder_confirmation &&
          user.can_admin_all_resources? &&
          Gitlab.config.gitlab.impersonation_enabled
      end

      private

      attr_reader :user
    end
  end
end
