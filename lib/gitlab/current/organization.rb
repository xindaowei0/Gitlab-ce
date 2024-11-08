# frozen_string_literal: true

module Gitlab
  module Current
    class Organization
      include Gitlab::InternalEventsTracking

      attr_reader :params, :user

      def initialize(params: {}, user: nil)
        @params = params
        @user = user
      end

      def organization
        from_params || from_user || fallback_organization
      end

      def from_params
        from_group_params || from_organization_params
      end

      def from_user
        return unless user

        ::Organizations::Organization.with_user(user).first
      end

      private

      def from_group_params
        path = params[:namespace_id] || params[:group_id]
        path ||= params[:id] if params[:controller] == 'groups'

        return if path.blank?

        ::Organizations::Organization.with_namespace_path(path).first
      end

      def from_organization_params
        path = params[:organization_path]
        return if path.blank?

        ::Organizations::Organization.find_by_path(path)
      end

      def fallback_organization
        track_internal_event(
          'fallback_current_organization_to_default',
          additional_properties: {
            label: Gitlab::ApplicationContext.current_context_attribute(:caller_id)
          }
        )

        ::Organizations::Organization.default_organization
      end
    end
  end
end
