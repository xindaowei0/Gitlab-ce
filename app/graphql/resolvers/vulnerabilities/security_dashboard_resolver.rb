# frozen_string_literal: true

module Resolvers
  module Vulnerabilities
    class SecurityDashboardResolver < BaseResolver
      argument :gid, Types::GlobalIDType,
        required: true,
        description: 'ID of the Group/Project/Organization.'

      type Types::Vulnerabilities::SecurityDashboardType, null: true

      def resolve(gid:)
        GitlabSchema.object_from_id(gid)
      end
    end
  end
end
