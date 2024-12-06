# frozen_string_literal: true

module Resolvers
  module Projects
    module ContainerRegistry
      module Protection
        class TagRulesResolver < BaseResolver
          type Types::ContainerRegistry::Protection::TagRuleType.connection_type, null: true

          alias_method :project, :object

          def resolve(**_args)
            return [] unless Feature.enabled?(:container_registry_protected_tags, project)

            project.container_registry_protection_tag_rules
          end
        end
      end
    end
  end
end
