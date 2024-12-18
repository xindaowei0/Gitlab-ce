# frozen_string_literal: true

module Gitlab
  module Metrics
    module BlackboxSlis
      class << self
        THRESHOLD_IN_SECONDS = 2

        def initialize_slis!
          request_labels = possible_request_labels
          Gitlab::Metrics::Sli::Apdex.initialize_sli(:black_box, request_labels)
          Gitlab::Metrics::Sli::ErrorRate.initialize_sli(:black_box, request_labels)
        end

        def apdex
          Gitlab::Metrics::Sli::Apdex[:black_box]
        end

        def error_rate
          Gitlab::Metrics::Sli::ErrorRate[:black_box]
        end

        def record_apdex(labels, duration)
          apdex.increment(labels: labels, success: duration < THRESHOLD_IN_SECONDS)
        end

        def record_error(labels)
          error_rate.increment(labels: labels, error: true)
        end

        private

        def possible_request_labels
          [{ feature_category: :error_budgets }]
        end
      end
    end
  end
end
