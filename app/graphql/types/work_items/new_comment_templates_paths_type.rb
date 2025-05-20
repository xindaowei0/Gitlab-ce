# frozen_string_literal: true

module Types
  module WorkItems
    class NewCommentTemplatesPathsType < BaseObject # rubocop: disable Graphql/AuthorizeTypes -- this type is authorized by the resolver
      graphql_name 'NewCommentTemplatesPathsType'

      field :href, GraphQL::Types::String,
        null: false,
        description: 'Management Link to the comment template.'
      field :text, GraphQL::Types::String,
        null: true,
        description: 'Name of the comment template scope.'
    end
  end
end
