# frozen_string_literal: true

module Types
  module Namespaces
    module UrlLinks
      class UserNamespaceLinksType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        implements ::Types::Namespaces::UrlLinks
      end
    end
  end
end
