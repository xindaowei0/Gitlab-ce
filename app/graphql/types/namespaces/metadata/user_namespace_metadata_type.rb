# frozen_string_literal: true

module Types
  module Namespaces
    module Metadata
      class UserNamespaceMetadataType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        graphql_name 'UserNamespaceMetadataType'
        implements ::Types::Namespaces::Metadata
      end
    end
  end
end
