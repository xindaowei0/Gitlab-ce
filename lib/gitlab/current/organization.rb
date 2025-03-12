# frozen_string_literal: true

module Gitlab
  module Current
    class Organization
      attr_reader :params, :organization_id, :user

      def initialize(params: {}, organization_id: nil, user: nil)
        @params = params
        @organization_id = organization_id
        @user = user
      end

      def organization
        # TODO: Fail hard when no organization found
        from_organization_id || raise_error
      end

      def self.from_request(request, fallback_default: false)
        self.from_id(
          request.params[:organization_id] ||
          request.headers[:HTTP_X_GITLAB_ORGANIZATION_ID] ||
          request.session[:organization_id] ||
          (fallback_default ? ::Organizations::Organization::DEFAULT_ORGANIZATION_ID : nil)
        )
      end

      def self.from_id(id)
        self.new(
          organization_id: id
        )
      end

      private

      def from_params
        from_group_params || from_organization_params
      end

      def from_user
        return unless user

        ::Organizations::Organization.with_user(user).first
      end

      def raise_error
        raise ActiveRecord::RecordNotFound, "Cannot figure out organization: #{organization_id}"
      end

      def from_group_params
        path = params[:namespace_id] || params[:group_id]
        path ||= params[:id] if params[:controller] == 'groups'

        return if path.blank?

        ::Organizations::Organization.with_namespace_path(path).first
      end

      def from_organization_id
        return if organization_id.blank?

        ::Organizations::Organization.find_by_id(organization_id)
      end

      def from_organization_params
        path = params[:organization_path]
        return if path.blank?

        ::Organizations::Organization.find_by_path(path)
      end

      def fallback_organization
        Gitlab::Organizations::FallbackOrganizationTracker.enable

        ::Organizations::Organization.default_organization
      end
    end
  end
end
