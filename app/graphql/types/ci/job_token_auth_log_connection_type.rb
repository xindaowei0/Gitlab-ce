# frozen_string_literal: true

module Types
  module Ci
    # rubocop: disable GraphQL/GraphqlName -- doesn't require as represents connection type
    # rubocop: disable Graphql/AuthorizeTypes -- doesn't require as represents connection type
    class JobTokenAuthLogConnectionType < GraphQL::Types::Relay::BaseConnection
    end
    # rubocop: enable Graphql/AuthorizeTypes
    # rubocop: enable GraphQL/GraphqlName
  end
end
