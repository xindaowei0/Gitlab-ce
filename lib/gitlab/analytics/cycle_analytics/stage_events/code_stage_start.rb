# frozen_string_literal: true

module Gitlab
  module Analytics
    module CycleAnalytics
      module StageEvents
        class CodeStageStart < SimpleStageEvent
          def self.name
            s_("CycleAnalyticsEvent|Issue first mentioned in a commit")
          end

          def self.identifier
            :code_stage_start
          end

          def object_type
            MergeRequest
          end

          def timestamp_projection
            issue_metrics_table[:first_mentioned_in_commit_at]
          end

          def apply_query_customization(query)
            query.tap do |q|
              inner_join(q, mr_closing_issues_table[:merge_request_id])
              inner_join(q, issue_metrics_table[:issue_id], mr_closing_issues_table[:issue_id])
            end
          end
        end
      end
    end
  end
end
