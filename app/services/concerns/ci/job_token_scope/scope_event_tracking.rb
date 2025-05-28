# frozen_string_literal: true

module Ci
  module JobTokenScope
    module ScopeEventTracking
      def track_event(scope)
        return unless scope.default_permissions?

        ::Gitlab::InternalEvents.track_event(
          'fine_grained_permissions_enabled_for_job_token_allowlist_entry',
          project: scope.source_project,
          additional_properties: {
            label: scope.id,
            property: scope.class.name.demodulize.underscore,
            self_scope: scope.source_project_id == scope.try(:target_project_id)
          }
        )
      end
    end
  end
end
