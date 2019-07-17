# frozen_string_literal: true

# This module adds additional performance metrics to the grape logger
module Gitlab
  module GrapeLogging
    module Loggers
      class PerfLogger < ::GrapeLogging::Loggers::Base
        def parameters(_, _)
          {
            gitaly_calls: Gitlab::GitalyClient.get_request_count,
            gitaly_duration: Gitlab::GitalyClient.query_time_ms
          }.merge(rugged_data)
        end

        def rugged_data
          rugged_calls = Gitlab::RuggedClient.query_count

          if rugged_calls > 0
            {
              rugged_calls: rugged_calls,
              rugged_duration: Gitlab::RuggedClient.query_time_ms
            }
          else
            {}
          end
        end
      end
    end
  end
end
