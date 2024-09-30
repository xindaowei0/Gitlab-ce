#!/usr/bin/env ruby
# frozen_string_literal: true

# Internal Events Tracking Redis Key Debugger
#
# This script provides debug information about the actually redis keys being queried by a metric.
#
# Usage:
#   Run this script in your terminal with a metric name as command-line arguments. It will
#   display the redis keys used to compute the metric at this point in time.
#
# Example:
#   To debug 'redis_hll_counters.ide_edit.g_edit_by_web_ide_weekly', execute:
#   ```
#   bin/rails runner scripts/internal_events/redis_key.rb redis_hll_counters.ide_edit.g_edit_by_web_ide_weekly
#   ```
#
#

unless defined?(Rails)
  puts <<~TEXT

    Error! The Internal Events Tracking Monitor could not access the Rails context!

      Ensure GDK is running, then run:

      bin/rails runner scripts/internal_events/monitor.rb #{ARGV.join(' ')}

  TEXT

  exit! 1
end

class Redis
  alias_method :original_pfcount, :pfcount

  def pfcount(*keys)
    keys.each do |key|
      puts key
    end

    original_pfcount(*keys)
  end

  alias_method :original_get, :get

  def get(key)
    puts key

    original_get(key)
  end
end

definition = Gitlab::Usage::MetricDefinition.definitions[ARGV[0]]
metric = Gitlab::Usage::Metric.new(definition)
metric.send(:instrumentation_object).value
