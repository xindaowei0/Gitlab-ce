# frozen_string_literal: true

module Gitlab
  module Metrics
    module Dashboard
      module Stages
        class MetricsFilter < BaseStage
          # Eliminates any panels which should not be included
          # based on the specified metrics. If no metrics are
          # specified, then all metrics will be included.
          def transform!
            for_metrics do |metric|
              metric_record = common_metrics.find { |m| m.identifier == metric[:id] }
              metric[:metric_id] = metric_record.id if metric_record
            end
          end
        end
      end
    end
  end
end
