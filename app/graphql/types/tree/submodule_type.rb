# frozen_string_literal: true
module Types
  module Tree
    # rubocop: disable Graphql/AuthorizeTypes
    # This is presented through `Repository` that has its own authorization
    class SubmoduleType < BaseObject
      implements Types::Tree::EntryType

      graphql_name 'Submodule'

      field :web_url, type: GraphQL::STRING_TYPE, null: true, resolve: -> (obj, args, ctx) do
        submodule_links(obj).first
      end
      field :tree_url, type: GraphQL::STRING_TYPE, null: true, resolve: -> (obj, args, ctx) do
        submodule_links(obj).last
      end

      def self.submodule_links(submodule)
        @links ||= SubmoduleHelper.submodule_links(submodule, submodule.commit_id, submodule.repository)
      end
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
