# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class CountCiRunnerManagerExecutorTypesMetric < DatabaseMetric
          operation :count

          relation do
            ::Ci::RunnerManager.group(:executor_type)
          end
        end
      end
    end
  end
end
