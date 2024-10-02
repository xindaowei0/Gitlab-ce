# frozen_string_literal: true

module Admin
  module UsersHelper
    def new_user_organization_field_app_data
      default_organization = ::Organizations::Organization.default_organization

      {
        has_organizations_excluding_default: ::Organizations::Organization.without_default.present?,
        default_organization: default_organization.slice(
          :id,
          :name
        ).merge({ avatar_url: default_organization.avatar_url(size: 128) })
      }.to_json
    end
  end
end
