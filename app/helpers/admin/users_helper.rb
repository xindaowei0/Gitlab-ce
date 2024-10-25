# frozen_string_literal: true

module Admin
  module UsersHelper
    def show_admin_user_organization_field?
      Feature.enabled?(:ui_for_organizations, current_user) && ::Organizations::Organization.exists?
    end

    def admin_new_user_organization_field_app_data
      initial_organization = ::Organizations::Organization.first

      {
        has_multiple_organizations: ::Organizations::Organization.limit(2).count > 1,
        initial_organization: initial_organization.slice(
          :id,
          :name
        ).merge({ avatar_url: initial_organization.avatar_url(size: 96) })
      }.to_json
    end

    def admin_edit_user_organization_field_app_data(user)
      organization_user = user.organization_users.by_user(user).first

      {
        access_level: organization_user.access_level
      }.to_json
    end
  end
end
