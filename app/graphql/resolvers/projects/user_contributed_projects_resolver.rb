# frozen_string_literal: true

module Resolvers
  module Projects
    class UserContributedProjectsResolver < BaseResolver
      type Types::ProjectType.connection_type, null: true

      argument :sort, Types::Projects::ProjectSortEnum,
        description: 'Sort contributed projects.',
        required: false,
        default_value: :latest_activity_desc

      argument :min_access_level, ::Types::AccessLevelEnum,
        required: false,
        description: 'Return only projects where current user has at least the specified access level.'

      argument :programming_language_name, GraphQL::Types::String,
        required: false,
        description: 'Filter projects by programming language name (case insensitive). For example: "css" or "ruby".'

      alias_method :user, :object

      def resolve(**args)
        ContributedProjectsFinder.new(
          user: user,
          current_user: current_user,
          params: {
            order_by: args[:sort],
            min_access_level: args[:min_access_level],
            programming_language_name: args[:programming_language_name]
          }
        ).execute.joined(user)
      end
    end
  end
end
