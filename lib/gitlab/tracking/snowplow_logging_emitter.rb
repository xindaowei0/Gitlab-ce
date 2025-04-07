# frozen_string_literal: true

module Gitlab
  module Tracking
    # Custom Snowplow emitter with payload logging capabilities
    class SnowplowLoggingEmitter < SnowplowTracker::AsyncEmitter
      def send_requests(events)
        if ::Feature.enabled?('collect_product_usage_events', :instance)
          events.each do |event|
            event_logger.info(event.to_json)
          end
        end

        super
      end

      private

      def event_logger
        @event_logger ||= SnowplowEventLogger.build
      end
    end
  end
end
