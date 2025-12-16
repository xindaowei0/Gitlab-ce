# frozen_string_literal: true

module Gitlab
  module Graphql
    module Authz
      # Finds GranularScope directives by checking field, owner, implementing type, and return type
      class DirectiveFinder
        include AuthzHelpers

        def initialize(field)
          @field = field
        end

        def find(object)
          find_on_field ||
            find_on_owner ||
            find_on_implementing_type(object) ||
            find_on_return_type
        end

        private

        def find_on_field
          find_directive(@field)
        end

        def find_on_owner
          return if mutation_response_field?

          find_directive(@field.owner)
        end

        def mutation_response_field?
          mutation_field?(@field) && field_returns_domain_object?(@field)
        end

        def find_on_implementing_type(object)
          return unless @field.owner.respond_to?(:kind) && @field.owner.kind&.interface? && object

          implementing_type = resolve_implementing_type(object)
          find_directive(implementing_type)
        end

        def find_on_return_type
          return_type = unwrap_type(@field.type)

          find_directive(return_type)
        end

        def resolve_implementing_type(object)
          # Unwrap GraphQL type wrappers and presenters to get the underlying model
          model = unwrap_object(object)
          # Use model's class name to find the GraphQL type (e.g., Issue -> "Issue")
          GitlabSchema.types[model.class.name]
        end

        def find_directive(field_or_type)
          return unless field_or_type.respond_to?(:directives)

          field_or_type.directives.find { |d| d.is_a?(Directives::Authz::GranularScope) }
        end
      end
    end
  end
end
