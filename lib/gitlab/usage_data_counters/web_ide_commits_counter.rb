# frozen_string_literal: true

module Gitlab
  module UsageDataCounters
    class WebIdeCommitsCounter < BaseRedisCounter
      class << self
        def redis_counter_key
          'WEB_IDE_COMMITS_COUNT'.freeze
        end
      end
    end
  end
end
