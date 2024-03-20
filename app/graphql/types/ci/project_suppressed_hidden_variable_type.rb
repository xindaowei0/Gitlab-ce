# frozen_string_literal: true

module Types
  module Ci
    # rubocop: disable Graphql/AuthorizeTypes -- No authority required
    class ProjectSuppressedHiddenVariableType < ProjectVariableType
      def value
        object.hidden? ? nil : object.value
      end
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
