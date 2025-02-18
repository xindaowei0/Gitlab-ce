# frozen_string_literal: true

module Resolvers
  class UserContributedGroupsResolver < BaseResolver
    type Types::GroupType.connection_type, null: true

    argument :sort, Types::GroupSortEnum,
      description: 'Sort contributed groups.',
      required: false,
      default_value: :name_asc

    alias_method :user, :object

    def resolve(*) # rubocop:disable GraphQL/UnusedArgument -- will remove later
      ContributedGroupsFinder.new(user).execute(current_user)
    end
  end
end
