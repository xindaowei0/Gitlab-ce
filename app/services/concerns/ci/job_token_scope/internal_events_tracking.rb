# frozen_string_literal: true

module Ci
  module JobTokenScope
    module InternalEventsTracking
      include Gitlab::InternalEventsTracking

      def track_job_token_scope_setting_changes(ci_cd_settings, user)
        scope_change = ci_cd_settings.previous_changes[:inbound_job_token_scope_enabled]
        puts "XXX #{scope_change}"
        tracked_event = if scope_change == [false, true]
                          'enable_inbound_job_token_scope'
                        elsif scope_change == [true, false]
                          'disable_inbound_job_token_scope'
                        end

        return unless tracked_event

        track_internal_event(
          tracked_event,
          user: user,
          project: ci_cd_settings.project
        )
      end
    end
  end
end
