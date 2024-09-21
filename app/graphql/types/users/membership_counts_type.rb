module Types
  module Users
    class MembershipCountsType < Types::BaseObject
      graphql_name 'MembershipCounts'
      description 'Counts of user group and project memberships.'

      field :group_count, GraphQL::Types::Int, description: 'Count of group memberships.'
      field :project_count, GraphQL::Types::Int, description: 'Count of project memberships.'
    end
  end
end