# frozen_string_literal: true

module Gitlab
  module Middleware
    # Middleware that enables organization-scoped routing by mapping organization-prefixed URLs
    # to existing routes while setting the organization context.
    #
    # This middleware intercepts requests with the pattern `/o/:organization_path/*path` and:
    # 1. Validates the organization exists
    # 2. Sets Current.organization for the request context
    # 3. Strips the prefix and routes to the non-org prefixed path
    # 4. Preserves the original organization-prefixed URL in env['action_dispatch.original_path']
    #
    # Example:
    #   Request: GET /o/my-org/projects
    #   - Finds organization with path 'my-org'
    #   - Sets Current.organization = organization
    #   - Strips prefix and routes to /projects
    #   - Controller receives correct path parameters for /projects route
    #   - Original URL available in env['action_dispatch.original_path']
    #
    # This effectively creates organization-scoped versions of all existing routes without
    # requiring duplicate route definitions or controller modifications.
    class OrganizationRouting
      def call(env)
        # Use the path parameters that Rails routing has already parsed
        path_params = env['action_dispatch.request.path_parameters']

        org_path = path_params[:organization_path]

        user = extract_current_user(env)

        # Use Current::Organization to find the organization context
        organization = Gitlab::Current::Organization.new(
          params: { organization_path: org_path },
          headers: env,
          user: user
        ).organization

        return not_found_response unless organization

        # rubocop:disable Gitlab/AvoidCurrentOrganization -- Middleware is appropriate layer for organization routing
        ::Current.organization = organization
        # rubocop:enable Gitlab/AvoidCurrentOrganization

        # Store the original org-prefixed path using Rails standard
        env['action_dispatch.original_path'] = env['PATH_INFO']

        # Strip the org prefix and route to the non-org prefixed path
        remaining_path = path_params[:path] ? "/#{path_params[:path]}" : "/"
        env['PATH_INFO'] = remaining_path

        # Remove the organization routing parameters since we're now routing to the stripped path
        env['action_dispatch.request.path_parameters'] = {}

        # Route to the non-org prefixed route
        Rails.application.routes.call(env)
      end

      private

      def extract_current_user(env)
        warden = env['warden']
        return unless warden

        # Check if user is already authenticated without triggering authentication flows
        return unless warden.authenticated?(:user)

        warden.user(:user)
      end

      def not_found_response
        [404, { 'Content-Type' => 'text/html' }, ['Organization not found']]
      end
    end
  end
end
