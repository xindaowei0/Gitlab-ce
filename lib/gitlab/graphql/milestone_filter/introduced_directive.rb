# frozen_string_literal: true

module Gitlab
  module Graphql
    module MilestoneFilter
      # Define the introduced directive for controlling field visibility based on milestone
      class IntroducedDirective < GraphQL::Schema::Directive
        graphql_name "introduced"
        description "Marks a field as introduced in a specific milestone. Fields with a milestone higher than the current one will be hidden."

        argument :milestone, String, required: true,
          description: "The version milestone when this field was introduced (e.g. '18.0')"

        # Location where this directive can be used
        locations(
          GraphQL::Schema::Directive::QUERY,                  # On a query operation
          GraphQL::Schema::Directive::MUTATION,               # On a mutation operation
          GraphQL::Schema::Directive::SUBSCRIPTION,           # On a subscription operation
          GraphQL::Schema::Directive::FIELD,                  # On a field
          GraphQL::Schema::Directive::FRAGMENT_DEFINITION,    # On a fragment definition
          GraphQL::Schema::Directive::FRAGMENT_SPREAD,        # On a fragment spread
          GraphQL::Schema::Directive::INLINE_FRAGMENT,        # On an inline fragment
          GraphQL::Schema::Directive::SCHEMA,                 # On a schema definition
          GraphQL::Schema::Directive::SCALAR,                 # On a scalar type definition
          GraphQL::Schema::Directive::OBJECT,                 # On an object type definition
          GraphQL::Schema::Directive::FIELD_DEFINITION,       # On a field definition
          GraphQL::Schema::Directive::ARGUMENT_DEFINITION,    # On an argument definition
          GraphQL::Schema::Directive::INTERFACE,              # On an interface definition
          GraphQL::Schema::Directive::UNION,                  # On a union definition
          GraphQL::Schema::Directive::ENUM,                   # On an enum definition
          GraphQL::Schema::Directive::ENUM_VALUE,             # On an enum value definition
          GraphQL::Schema::Directive::INPUT_OBJECT,           # On an input object definition
          GraphQL::Schema::Directive::INPUT_FIELD_DEFINITION, # On an input field definition
          GraphQL::Schema::Directive::VARIABLE_DEFINITION     # On a variable definition
        )
      end
    end
  end
end
