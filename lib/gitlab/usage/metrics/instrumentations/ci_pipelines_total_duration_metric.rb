# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class CiPipelinesTotalDurationMetric < DatabaseMetric
          operation :sum, column: :duration

          relation { ::Ci::Pipeline }
        end
      end
    end
  end
end
