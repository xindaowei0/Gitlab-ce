# frozen_string_literal: true

module Gitlab
  module Metrics
    module GlqlSlis
      include Gitlab::Metrics::SliConfig

      puma_enabled!

      class << self
        def initialize_slis!
          glql_labels = possible_glql_labels
          Gitlab::Metrics::Sli::Apdex.initialize_sli(:glql, glql_labels)
          Gitlab::Metrics::Sli::ErrorRate.initialize_sli(:glql, glql_labels)
        end

        def record_apdex(labels:, success:)
          Gitlab::Metrics::Sli::Apdex[:glql].increment(labels: labels, success: success)
        end

        def record_error(labels:, error:)
          Gitlab::Metrics::Sli::ErrorRate[:glql].increment(labels: labels, error: error)
        end

        private

        def possible_glql_labels
          return [] unless Gitlab::Metrics::Environment.api?

          low_urgency = Gitlab::EndpointAttributes::Config::REQUEST_URGENCIES.fetch(:low).name
          possible_error_types = [:query_aborted, :other, nil]
          possible_error_types.map do |error_type|
            {
              error_type: error_type,
              query_urgency: low_urgency,
              feature_category: nil,
              endpoint_id: nil
            }
          end
        end
      end
    end
  end
end
