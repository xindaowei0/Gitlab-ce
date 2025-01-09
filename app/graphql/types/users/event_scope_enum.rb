# frozen_string_literal: true

module Types
  module Users
    class EventScopeEnum < BaseEnum
      graphql_name 'EventScope'
      description 'Event scope'

      value 'PERSONAL', value: 'personal', description: 'Your activity.'
      value 'STARRED_PROJECTS', value: 'starred_projects', description: 'Events for starred projects.'
      value 'ALL_PROJECTS', value: 'all_projects', description: 'Events for all projects.'
      value 'FOLLOWED_USERS', value: 'followed_users', description: 'Events for followed users.'
    end
  end
end
