# frozen_string_literal: true

module ContainerRegistry
  module Protection
    module InternalEventsTracking
      include Gitlab::InternalEventsTracking

      # Track creation of container repository protection rules
      def track_repository_rule_creation(protection_rule)
        track_protection_rule_event(
          'create_container_repository_protection_rule',
          protection_rule
        )
      end

      # Track deletion of container repository protection rules
      def track_repository_rule_deletion(protection_rule)
        track_protection_rule_event(
          'delete_container_repository_protection_rule',
          protection_rule
        )
      end

      private

      # Generic method to track protection rule events
      def track_protection_rule_event(event_name, protection_rule, additional_properties = {})
        params = {
          project: protection_rule.project,
          namespace: protection_rule.project.namespace,
          user: current_user
        }

        params[:additional_properties] = additional_properties unless additional_properties.empty?

        track_internal_event(event_name, **params)
      end
    end
  end
end
