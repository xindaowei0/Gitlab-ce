# frozen_string_literal: true

module Types
  module Organizations
    class OrganizationUserType < BaseObject
      graphql_name 'OrganizationUser'
      description 'A user with access to the organization.'

      include UsersHelper

      authorize :read_organization_user

      alias_method :organization_user, :object

      field :access_level,
        ::Types::Organizations::OrganizationUserAccessLevelType,
        null: false,
        description: 'Access level of the user in the organization.',
        alpha: { milestone: '16.11' }
      field :badges,
        [::Types::Organizations::OrganizationUserBadgeType],
        null: true,
        description: 'Badges describing the user within the organization.',
        alpha: { milestone: '16.4' }
      field :id,
        GraphQL::Types::ID,
        null: false,
        description: 'ID of the organization user.',
        alpha: { milestone: '16.4' }
      field :is_last_organization_owner,
        GraphQL::Types::Boolean,
        null: false,
        description: 'Whether the user is the last owner of the organization.',
        alpha: { milestone: '16.11' }
      field :user,
        ::Types::UserType,
        null: false,
        description: 'User that is associated with the organization.',
        alpha: { milestone: '16.4' }

      def badges
        user_badges_in_admin_section(organization_user.user)
      end

      def is_last_organization_owner # rubocop:disable Naming/PredicateName -- Exposed as a field above
        organization_user.last_owner_of_the_organization?
      end

      def access_level
        organization_user.access_level_before_type_cast # To get integer value from enum
      end
    end
  end
end
