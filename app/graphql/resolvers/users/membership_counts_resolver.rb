# app/graphql/resolvers/users/membership_counts_resolver.rb

module Resolvers
  module Users
    class MembershipCountsResolver < BaseResolver
      type Types::Users::MembershipCountsType, null: false

      argument :member_role_ids, [::Types::GlobalIDType[::MemberRole]],
        required: false,
        description: 'Filter memberships by member role IDs.'

      argument :access_level_ids, [GraphQL::Types::Int],
        required: false,
        description: 'Filter memberships by access level IDs.'

      extras [:lookahead]

      def resolve(member_role_ids: nil, access_level_ids: nil, lookahead:)
        @member_role_ids = member_role_ids
        @access_level_ids = access_level_ids
        result = {}

        result[:group_count] = count_memberships(object.group_members) if lookahead.selects?(:group_count)
        result[:project_count] = count_memberships(object.project_members) if lookahead.selects?(:project_count)

        result
      end

      private

      def count_memberships(members)
        members = members.where(member_role_id: @member_role_ids.map(&:model_id)) if @member_role_ids.present?
        members = members.where(access_level: @access_level_ids) if @access_level_ids.present?
        members.count
      end
    end
  end
end