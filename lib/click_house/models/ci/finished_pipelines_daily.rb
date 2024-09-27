# frozen_string_literal: true

module ClickHouse # rubocop:disable Gitlab/BoundedContexts -- Existing module
  module Models
    module Ci
      class FinishedPipelinesDaily < FinishedPipelinesBase
        TIME_BUCKETS_LIMIT = 366

        def self.table_name
          'ci_finished_pipelines_daily'
        end

        def self.validate_time_window(from_time, to_time)
          return unless (to_time - from_time) / 1.day > TIME_BUCKETS_LIMIT

          "Maximum of #{TIME_BUCKETS_LIMIT} 1-day intervals can be requested"
        end
      end
    end
  end
end
