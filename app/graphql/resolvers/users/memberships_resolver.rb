module Resolvers
  module Users
    class MembershipsResolver < BaseResolver
      type Types::MemberInterface.connection_type, null: false

      argument :member_role_ids, [::Types::GlobalIDType[::MemberRole]],
               required: false,
               description: 'Filter memberships by member role IDs.'

      argument :access_level_ids, [GraphQL::Types::Int],
               required: false,
               description: 'Filter memberships by access level IDs.'

      def resolve(member_role_ids: nil, access_level_ids: nil)
        members = object.members

        members = members.where(member_role_id: member_role_ids.map(&:model_id)) if member_role_ids.present?
        members = members.where(access_level: access_level_ids) if access_level_ids.present?

        members
      end
    end
  end
end