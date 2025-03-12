# frozen_string_literal: true

module Gitlab
  module Current
    class Organization
      attr_reader :params, :host, :organization_id, :user

      def initialize(params: {}, host: nil, organization_id: nil, user: nil)
        @params = params
        @host = host
        @organization_id = organization_id
        @user = user
        @host = host
      end

      def organization
        # TODO: Fail hard when no organization found
        from_host || from_organization_id || from_default_host || raise_error
      end

      def self.from_request(request, fallback_default: false)
        self.new(host: request.host)
      end

      def self.from_id(id)
        self.new(organization_id: id)
      end

      private

      def from_host
        return unless host

        ::Organizations::Organization.find_by_host(host)
      end

      def from_default_host
        return unless host == ::Gitlab.config.gitlab.host

        ::Organizations::Organization.default_organization
      end

      def from_params
        from_group_params || from_organization_params
      end

      def from_user
        return unless user

        ::Organizations::Organization.with_user(user).first
      end

      def raise_error
        raise ActiveRecord::RecordNotFound, "Cannot figure out organization: #{organization_id} / #{host}"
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
