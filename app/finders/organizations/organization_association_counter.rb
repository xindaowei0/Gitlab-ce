# frozen_string_literal: true

module Organizations
  class OrganizationAssociationCounter
    # @param organization [Organizations::Organization]
    # @param current_user [User]
    def initialize(organization:, current_user:)
      @organization = organization
      @current_user = current_user
    end

    def execute
      return {} if organization.nil? || !authorized?

      association_counts
    end

    private

    attr_reader :organization, :current_user

    def association_counts
      {
        groups: Group.in_organization(organization).count,
        projects: Project.in_organization(organization).count,
        users: OrganizationUser.in_organization(organization).count
      }
    end

    def authorized?
      Ability.allowed?(current_user, :admin_organization, organization)
    end
  end
end
