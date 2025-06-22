# frozen_string_literal: true

class ProjectDuoCatalogResourcePolicy < BasePolicy
  delegate { @subject.project }

  condition(:can_access_resource) do
    can?(:read_project)
  end

  rule { can_access_resource }.enable :read_duo_catalog_resource

  rule { can?(:developer_access) }.enable :create_duo_catalog_resource
  rule { can?(:developer_access) }.enable :update_duo_catalog_resource
  rule { can?(:developer_access) }.enable :destroy_duo_catalog_resource
end