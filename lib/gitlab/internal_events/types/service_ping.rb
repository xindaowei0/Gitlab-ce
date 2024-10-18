# frozen_string_literal: true

module Gitlab
  module InternalEvents
    module Types
      class ServicePing < SimpleDelegator
        class << self
          include Gitlab::UsageDataCounters::RedisCounter
        end

        KEY_EXPIRY_LENGTH = Gitlab::UsageDataCounters::HLLRedisCounter::KEY_EXPIRY_LENGTH

        def track
          return unless event_definition

          event_definition.event_selection_rules.each do |event_selection_rule|
            matches_filter = event_selection_rule.matches?(additional_properties)

            next unless matches_filter

            if event_selection_rule.total_counter?
              update_total_counter(event_selection_rule)
            else
              update_unique_counter(event_selection_rule)
            end
          end
        end

        def update_total_counter(event_selection_rule)
          expiry = KEY_EXPIRY_LENGTH if event_selection_rule.time_framed?

          # Overrides for legacy keys of total counters are handled in `increment`
          self.class.increment(event_selection_rule.redis_key_for_date, expiry: expiry)
        end

        def update_unique_counter(event_selection_rule)
          identifier_name = event_selection_rule.unique_identifier_name
          identifier = properties[identifier_name]

          unless identifier
            message = "#{event_selection_rule.name} should be triggered with a named parameter '#{identifier_name}'."
            Gitlab::AppJsonLogger.warn(message: message)
            return
          end

          # Use id for ActiveRecord objects, else normalize size of stored value
          unique_value = id(identifier) || identifier.hash

          # Overrides for legacy keys of unique counters are handled in `event_selection_rule.redis_key_for_date`
          Gitlab::Redis::HLL.add(
            key: event_selection_rule.redis_key_for_date,
            value: unique_value,
            expiry: KEY_EXPIRY_LENGTH
          )
        end
      end
    end
  end
end
