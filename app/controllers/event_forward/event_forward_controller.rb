# frozen_string_literal: true

module EventForward
  class EventForwardController < BaseActionController
    def forward
      process_events

      head :ok
    end

    private

    def process_events
      payload = Gitlab::Json.parse(request.raw_post)

      payload['data'].each do |event|
        # Using #input as it doesn't add things to payload like the tracker does
        # https://snowplow.github.io/snowplow-ruby-tracker/SnowplowTracker/Emitter.html#input-instance_method
        emitter.input(event)
      end

      logger.info("Enqueued events for forwarding. Count: #{payload['data'].size}")
    end

    def emitter
      @emitter ||= Gitlab::Tracking.tracker.send(:emitter) # rubocop:disable GitlabSecurity/PublicSend -- We need to access the emitter to add events
    end

    def logger
      @logger ||= EventForward::Logger.build
    end
  end
end
