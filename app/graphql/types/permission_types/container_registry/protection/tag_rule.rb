# frozen_string_literal: true

module Types
  module PermissionTypes
    module ContainerRegistry
      module Protection
        class TagRule < BasePermissionType
          graphql_name 'ContainerRegistryProtectionTagRulePermissions'

          ability_field :destroy_protection_tag_rule,
            name: 'destroy_protection_tag_rule',
            resolver_method: :destroy_protection_tag_rule
        end
      end
    end
  end
end
