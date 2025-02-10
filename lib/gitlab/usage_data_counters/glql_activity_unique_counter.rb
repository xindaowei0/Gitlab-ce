# frozen_string_literal: true

module Gitlab
  module UsageDataCounters
    module GlqlActivityUniqueCounter
      # GITLAB_GLQL_REQUEST_ACTION = 'i_g_knowledge_glql_request'
      GITLAB_GLQL_REQUEST_ACTION = 'error_tracking_view_details'
      OPERATION_NAME = 'GLQL'

      class << self
        def track_api_request_when_trackable(operation_name:, user:)
          operation_name == OPERATION_NAME && track_unique_action_by_user(GITLAB_GLQL_REQUEST_ACTION, user)
        end

        private

        def track_unique_action_by_user(action, user)
          return unless user

          track_unique_action(action, user.id)
        end

        def track_unique_action(action, value)
          Gitlab::UsageDataCounters::HLLRedisCounter.track_usage_event(action, value)
        end
      end
    end
  end
end
