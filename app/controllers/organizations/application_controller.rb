# frozen_string_literal: true

module Organizations
  class ApplicationController < ::ApplicationController
    before_action :check_feature_flag!
    before_action :organization

    helper_method :organization

    layout 'organization'

    private

    def organization
      organization_path = params.permit(:organization_path)[:organization_path]

      @organization = if organization_path.nil?
                        Organizations::Organization.default_organization
                      else
                        Organizations::Organization.find_by_path(organization_path)
                      end

      # Redirect or show 404 if organization not found
      render_404 if @organization.nil?

      @organization
    end
    strong_memoize_attr :organization

    def check_feature_flag!
      access_denied! unless Feature.enabled?(:ui_for_organizations, current_user)
    end

    def authorize_create_organization!
      access_denied! unless Feature.enabled?(:allow_organization_creation, current_user)
      access_denied! unless can?(current_user, :create_organization)
    end

    def authorize_read_organization!
      access_denied! unless can?(current_user, :read_organization, organization)
    end

    def authorize_read_organization_user!
      access_denied! unless can?(current_user, :read_organization_user, organization)
    end

    def authorize_admin_organization!
      access_denied! unless can?(current_user, :admin_organization, organization)
    end

    def authorize_create_group!
      access_denied! unless can?(current_user, :create_group, organization)
    end
  end
end
