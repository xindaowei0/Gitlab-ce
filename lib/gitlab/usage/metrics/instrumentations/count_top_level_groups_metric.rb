# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class CountTopLevelGroupsMetric < DatabaseMetric
          operation :count, column: :id

          metric_options do
            {
              batch_size: 10_000
            }
          end

          relation { Group.top_level }
        end
      end
    end
  end
end
