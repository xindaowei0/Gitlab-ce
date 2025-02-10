# frozen_string_literal: true

module Mutations
  module ContainerRepositories
    class Destroy < ::Mutations::ContainerRepositories::DestroyBase
      graphql_name 'DestroyContainerRepository'

      authorize :destroy_container_image

      argument :id,
        ::Types::GlobalIDType[::ContainerRepository],
        required: true,
        description: 'ID of the container repository.'

      field :container_repository,
        Types::ContainerRegistry::ContainerRepositoryType,
        null: false,
        description: 'Container repository policy after scheduling the deletion.'

      def resolve(id:)
        container_repository = authorized_find!(id: id)

        if tag_protection_rules_apply?(container_repository)
          return {
            container_repository: container_repository,
            errors: [_('Registry tags protected by tag rules')]
          }
        end

        container_repository.delete_scheduled! && audit_event(container_repository)
        track_event(:delete_repository, :container)

        {
          container_repository: container_repository,
          errors: []
        }
      end

      private

      def audit_event(repository)
        # defined in EE
      end

      def tag_protection_rules_apply?(container_repository)
        project = container_repository.project

        return false unless Feature.enabled?(:container_registry_protected_tags, project)
        return false unless project.container_registry_protection_tag_rules.present?

        access_level = current_user.max_member_access_for_project(project.id)
        rules = project.container_registry_protection_tag_rules.for_actions_and_access(['delete'], access_level)

        return false unless rules.present?

        true
      end
    end
  end
end

Mutations::ContainerRepositories::Destroy.prepend_mod
