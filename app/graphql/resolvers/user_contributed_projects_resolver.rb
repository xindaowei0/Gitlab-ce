# frozen_string_literal: true

module Resolvers
  class UserContributedProjectsResolver < BaseResolver
    type Types::ProjectType.connection_type, null: true

    argument :sort, Types::ProjectSortEnum,
      description: "Sort order of results. Format: `{PROPERTY}_{DIRECTION}`, " \
                   "for example: `NAME_ASC`",
      required: false,
      default_value: :latest_activity_desc

    alias_method :user, :object

    def resolve(**args)
      ContributedProjectsFinder.new(user).execute(current_user, order_by: args[:sort]).joined(user)
    end
  end
end
