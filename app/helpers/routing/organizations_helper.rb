# frozen_string_literal: true

module Routing
  module OrganizationsHelper
    extend ActiveSupport::Concern

    # Provides organization-aware url helpers by automatically switching between
    # organization-scoped routes (/o/:organization_path/...) and global routes
    # based on the current organization context.
    class MappedHelpers
      PATH_SUFFIX = '_path'
      URL_SUFFIX = '_url'

      mattr_accessor :already_installed, default: false

      def self.install
        return if already_installed

        url_helpers = Gitlab::Application.routes.url_helpers

        # Preserve the original root_url and root_path for use in specific circumstances.
        url_helpers.alias_method :unscoped_root_url, :root_url if url_helpers.respond_to?(:root_url)
        url_helpers.alias_method :unscoped_root_path, :root_path if url_helpers.respond_to?(:root_path)

        # Override URL helpers to be Organization context aware.
        override_module = build_override_module(route_names)
        url_helpers.prepend(override_module)

        self.already_installed = true
      end

      def self.current_organization
        # rubocop:disable Gitlab/AvoidCurrentOrganization -- Current organization not available earlier.
        Current.organization_assigned && Current.organization
        # rubocop:enable Gitlab/AvoidCurrentOrganization
      end

      def self.route_names
        # For blanket organization routing, we override ALL route helpers
        Rails.application.routes.routes.filter_map(&:name)
      end

      # Build a module that overrides URL helpers with organization-aware versions
      def self.build_override_module(route_names)
        Module.new do
          route_names.each do |route_name|
            [PATH_SUFFIX, URL_SUFFIX].each do |suffix|
              method_name = "#{route_name}#{suffix}"

              define_method(method_name) do |*args, **kwargs|
                uri_str = super(*args, **kwargs)

                current_organization = Routing::OrganizationsHelper::MappedHelpers.current_organization

                return uri_str unless current_organization && current_organization.scoped_paths?

                # Return Organization scoped paths as they are.
                uri = URI.parse(uri_str)
                return uri_str if Gitlab::Routing::OrganizationsHelper.organization_scoped_route?(uri.path)

                # Ensure path is Organization scoped.
                kwargs[:organization_path] ||= current_organization.path
                organization_path = kwargs.delete(:organization_path)
                path = uri.path == '/' ? '' : uri.path
                uri.path = "/o/#{organization_path}#{path}"
                uri.to_s
              end
            end
          end
        end
      end
    end

    included do
      Rails.application.config.after_routes_loaded do
        MappedHelpers.install
      end
    end
  end
end
