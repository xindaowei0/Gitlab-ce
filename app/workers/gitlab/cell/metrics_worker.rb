# frozen_string_literal: true

module Gitlab
  module Cell
    class MetricsWorker
      include ApplicationWorker

      data_consistency :sticky
      feature_category :cell
      idempotent!

      METRICS = [
        ::Gitlab::Cell::Metrics::SequencesMetrics
      ].freeze

      def perform
        METRICS.each(&:execute)

        true
      end
    end
  end
end
