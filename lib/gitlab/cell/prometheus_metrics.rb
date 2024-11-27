# frozen_string_literal: true

module Gitlab
  module Cell
    class PrometheusMetrics
      extend Gitlab::Utils::StrongMemoize

      class << self
        def fetch(name)
          metrics.fetch(name)
        end

        private

        def metrics
          strong_memoize_attr(:metrics) do
            {
              gauge_cell_sequences_current_value_metrics: Gitlab::Metrics.gauge(
                :cell_sequences_current_value_metrics,
                'Collects the current value for cell sequences metrics'
              ),
              gauge_cell_sequences_max_value_metrics: Gitlab::Metrics.gauge(
                :cell_sequences_max_value_metrics,
                'Collects the max value for cell sequences metrics',
                {},
                :max
              ),
              gauge_cell_sequences_min_value_metrics: Gitlab::Metrics.gauge(
                :cell_sequences_min_value_metrics,
                'Collects the min value for cell sequences metrics',
                {},
                :min
              )
            }
          end
        end
      end
    end
  end
end
