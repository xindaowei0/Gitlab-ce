# frozen_string_literal: true

module Gitlab
  module Usage
    class EventSelectionRule
      include Gitlab::Usage::TimeSeriesStorable
      include Gitlab::Usage::TimeFrame

      COUNTER_KEY_PREFIX = "{event_counters}_"

      attr_reader :filter, :name, :unique

      def initialize(name:, time_framed:, filter: {}, unique: nil)
        @name = name
        @time_framed = time_framed
        @filter = filter || {}
        @unique = unique
      end

      def redis_key_for_date(date = Date.today)
        redis_key(nil, date)
      end

      def redis_keys_for_time_frame(time_frame)
        if time_frame == 'all'
          [redis_key]
        else
          keys_for_aggregation(events: [path_part_of_redis_key], **time_constraint(time_frame))
        end
      end

      def time_framed?
        @time_framed
      end

      def total_counter?
        unique.nil?
      end

      # Implementing `==` to make sure that `a == b` is true if and only if `a` and `b` have equal properties
      def ==(other)
        @name == other.name &&
          time_framed? == other.time_framed? &&
          @filter == other.filter &&
          @unique == other.unique
      end

      alias_method :eql?, :==

      # Implementing `hash` because we are implementing `==` and we want to be able to use the objects as keys in a hash
      def hash
        [name, time_framed?, filter, unique].hash
      end

      private

      def redis_key(_event_name = nil, date = Date.today, _used_in_aggregate_metric = false)
        base_key = COUNTER_KEY_PREFIX + path_part_of_redis_key
        return base_key unless time_framed?

        apply_time_aggregation(base_key, date)
      end

      def time_constraint(time_frame)
        case time_frame
        when '28d'
          monthly_time_range
        when '7d'
          weekly_time_range
        else
          raise "Unknown time frame: #{time_frame}"
        end
      end

      def path_part_of_redis_key
        path = name

        if filter.present?
          sorted_filter_keys = filter.keys.sort
          serialized_filter = sorted_filter_keys.map { |key| "#{key}:#{filter[key]}" }.join(',')
          path = "#{path}-filter:[#{serialized_filter}]"
        end

        path
      end
    end
  end
end
