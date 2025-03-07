# frozen_string_literal: true

module Types
  class MergeRequestDashboardListTypeEnum < BaseEnum
    graphql_name 'MergeRequestDashboardListType'
    description 'Values for merge request dashboard list type'

    value 'ACTION_BASED', 'Merge time by ascending order.', value: 'action_based'
    value 'ROLE_BASED', 'Merge time by ascending order.', value: 'role_based'
  end
end
