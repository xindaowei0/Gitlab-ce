# frozen_string_literal: true

module Gitlab
  module Tracking
    class SnowplowEventLogger < Gitlab::JsonLogger
      def self.file_name_noext
        'product_usage_events'
      end
    end
  end
end
