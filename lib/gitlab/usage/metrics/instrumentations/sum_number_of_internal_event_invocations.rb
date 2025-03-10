# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        # Usage example
        #
        # In metric YAML definition:
        #
        # instrumentation_class: TotalCountMetric
        # options:
        #   event: commit_pushed
        #
        class SumNumberOfInternalEventInvocations < BaseMetric
          include Gitlab::UsageDataCounters::RedisCounter

          def value
            internal_event_definitions = Gitlab::Tracking::EventDefinition.definitions.select(&:internal_events?)
            internal_event_definitions.sum do |event_definition|
              event_selection_rule = EventSelectionRule.new(name: event_definition.action, time_framed: true)
              keys = event_selection_rule.redis_keys_for_time_frame(time_frame)

              keys.sum do |key|
                redis_usage_data do
                  total_count(key)
                end
              end
            end
          end
        end
      end
    end
  end
end
