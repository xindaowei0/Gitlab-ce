# frozen_string_literal: true

module Gitlab
  module Graphql
    module Authz
      # Shared helpers for GraphQL authorization - handles type unwrapping and field identification
      module AuthzHelpers
        private

        # Unwraps GraphQL type wrappers to get to the underlying type
        # Handles:
        # - List types: [Type] -> Type
        # - NonNull types: Type! -> Type
        # - Connection types: TypeConnection -> Type
        def unwrap_type(type)
          if type.respond_to?(:of_type) && type.of_type
            unwrap_type(type.of_type)
          elsif type.respond_to?(:node_type) && type.node_type
            type.node_type
          else
            type
          end
        end

        # Unwraps GraphQL type wrappers and presenters to get the underlying Ruby object
        def unwrap_object(object)
          # Unwrap GraphQL type wrapper (e.g., Types::IssueType -> Issue)
          unwrapped = object.respond_to?(:object) ? object.object : object
          # Unwrap presenters (e.g., IssuePresenter -> Issue)
          unwrapped = unwrapped.__getobj__ if unwrapped.respond_to?(:__getobj__)
          unwrapped
        end

        def mutation_field?(field)
          field.owner.is_a?(Class) && field.owner <= ::Mutations::BaseMutation
        end

        def field_returns_domain_object?(field)
          return_type = unwrap_type(field.type)
          return_type.is_a?(Class) && return_type <= ::GraphQL::Schema::Object
        end
      end
    end
  end
end
