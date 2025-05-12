# frozen_string_literal: true

module ContainerRegistry
  module Protection
    module Concerns
      module TagRule
        extend ActiveSupport::Concern

        private

        def protected_for_delete?(project:, current_user:)
          return false unless has_tag_rules_for_delete?(project:, current_user:)
          return false unless project.has_container_registry_tags?

          true
        end

        def has_tag_rules_for_delete?(project:, current_user:)
          if Feature.enabled?(:container_registry_immutable_tags,
            project) && project.container_registry_protection_tag_rules.immutable.present?
            return true
          end

          return false if current_user.can_admin_all_resources?

          project.has_container_registry_protected_tag_rules?(
            action: 'delete',
            access_level: project.team.max_member_access(current_user.id),
            include_immutable: false
          )
        end
      end
    end
  end
end
