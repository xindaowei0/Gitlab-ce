# frozen_string_literal: true

module Types
  # rubocop: disable Graphql/AuthorizeTypes -- this type is authorized by the resolver
  module Ci
    class JobTokenAuthLogType < BaseObject
      graphql_name 'CiJobTokenAuthLog'

      field :path, GraphQL::Types::String,
        null: true,
        description: 'Origin project path.'

      field :last_authorized_at, Types::DateType,
        null: true,
        description: 'Last authorization date time.'

      def path
        object.origin_project.path.dup.force_encoding('UTF-8')
      end
    end
  end
  # rubocop: enable Graphql/AuthorizeTypes
end
