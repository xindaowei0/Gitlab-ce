# frozen_string_literal: true

module Types
  module Ci
    module JobTokenScope
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is handled by parent class
      class ScopesType < BaseObject
        graphql_name 'CiJobTokenScopes'

        description 'TODO'

        field :ci_job_token_scope_links,
          [Types::Ci::JobTokenScope::LinkType],
          null: true,
          description: 'TODO'
        
        field :group_links_count, 
          GraphQL::Types::Int, 
          null: false,
          description: 'TODO'
        
        field :project_links_count, 
          GraphQL::Types::Int, 
          null: false,
          description: 'TODO'
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
