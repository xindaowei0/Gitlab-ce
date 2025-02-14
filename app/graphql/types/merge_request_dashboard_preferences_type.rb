# frozen_string_literal: true

module Types
  class MergeRequestDashboardPreferencesType < ::Types::BaseObject
    graphql_name 'MergeRequestDashboardPreferences'
    description ''

    field :show_labels, GraphQL::Types::Boolean, null: false,
      description: '.'
  end
end
