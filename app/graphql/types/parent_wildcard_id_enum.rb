# frozen_string_literal: true

module Types
  class ParentWildcardIdEnum < BaseEnum
    graphql_name 'ParentWildcardId'
    description 'Parent ID wildcard values'

    value 'NONE', 'No parent is assigned.'
    value 'ANY', 'Any parent is assigned.'
  end
end
