# frozen_string_literal: true

module Gitlab
  module Analytics
    module CycleAnalytics
      module StageEvents
        class MergeRequestApprovedAt < MetricsBasedStageEvent
          def self.name
            s_("CycleAnalyticsEvent|Merge request approved")
          end

          def self.identifier
            :merge_request_approved_at
          end

          def object_type
            MergeRequest::ApprovalMetrics
          end

          def column_list
            [mr_metrics_table[:last_approved_at]]
          end
        end
      end
    end
  end
end
