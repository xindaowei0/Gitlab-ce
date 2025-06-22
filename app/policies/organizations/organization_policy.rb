# frozen_string_literal: true

module Organizations
  class OrganizationPolicy < BasePolicy
    condition(:organization_user) { @subject.user?(@user) }

    desc "User owns the organization"
    condition(:organization_owner) { owns_organization?(@subject) }

    desc 'Organization is public'
    condition(:public_organization, scope: :subject, score: 0) { @subject.public? }

    rule { public_organization }.policy do
      enable :read_organization
    end

    rule { admin }.policy do
      enable :admin_organization
      enable :create_group
      enable :read_organization
      enable :read_organization_user
    end

    rule { organization_owner }.policy do
      enable :admin_organization
      enable :read_organization_user
    end

    rule { organization_user }.policy do
      enable :read_organization
      enable :create_group
    end

    rule { can?(:read_organization) }.enable :read_duo_catalog_server
    rule { can?(:admin_organization) }.enable :create_duo_catalog_server
    rule { can?(:admin_organization) }.enable :update_duo_catalog_server
    rule { can?(:admin_organization) }.enable :destroy_duo_catalog_server

    rule { can?(:read_organization) }.enable :read_duo_catalog_server_version
    rule { can?(:admin_organization) }.enable :create_duo_catalog_server_version
    rule { can?(:admin_organization) }.enable :update_duo_catalog_server_version
    rule { can?(:admin_organization) }.enable :destroy_duo_catalog_server_version
  end
end

Organizations::OrganizationPolicy.prepend_mod_with('Organizations::OrganizationPolicy')
