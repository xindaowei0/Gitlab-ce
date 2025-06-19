# frozen_string_literal: true

module Types
  module Namespaces
    module LinkPaths
      class CommentTemplateType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        field :text,
          GraphQL::Types::String,
          null: false,
          description: 'Text used on the template path'
        field :href,
          GraphQL::Types::String,
          null: false,
          description: 'Path of the comment template'
      end
    end
  end
end
