# frozen_string_literal: true

module Types
  module Vulnerabilities
    class SecurityDashboardType < BaseObject
      graphql_name 'SecurityDashboard'
      description 'Includes all security-related dashboard types'

      authorize :read_vulnerabilities

      field :vulnerability_severities_count, ::Types::VulnerabilitySeveritiesCountType,
        null: true,
        description: 'Counts for each vulnerability severity in the group and its subgroups.',
        resolver: ::Resolvers::VulnerabilitySeveritiesCountResolver
    end
  end
end
