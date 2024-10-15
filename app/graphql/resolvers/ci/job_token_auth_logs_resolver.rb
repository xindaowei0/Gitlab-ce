# frozen_string_literal: true

module Resolvers
  module Ci
    class JobTokenAuthLogsResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      authorize :admin_project
      description 'Container exposing job token authorizations from authorized projects.'
      type ::Types::Ci::JobTokenAuthLogType, null: true

      def resolve
        authorize!(object)

        ::Ci::JobToken::Authorization.for_project(object).preload_origin_project
      end
    end
  end
end
