# frozen_string_literal: true

# rubocop:disable Graphql/AuthorizeTypes -- No need to authorize as it only has access level integer and string values
module Types
  module Organizations
    class OrganizationUserAccessLevelType < Types::BaseObject
      graphql_name 'OrganizationUserAccess'
      description 'Represents the access level of a relationship between a User and Organization that it is related to'

      field :integer_value, GraphQL::Types::Int,
        description: 'Integer representation of access level.',
        alpha: { milestone: '16.11' },
        method: :to_i

      field :string_value, Types::Organizations::OrganizationUserAccessLevelEnum,
        description: 'String representation of access level.',
        alpha: { milestone: '16.11' },
        method: :to_i
    end
  end
end
# rubocop:enable Graphql/AuthorizeTypes
