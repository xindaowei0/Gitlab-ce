# frozen_string_literal: true

module Gitlab
  module Tracking
    module InstrumentationLayer
      def track_event(event_name, additional_properties: {}, **kwargs)
        Gitlab::InternalEvents.track_event(event_name, additional_properties: additional_properties, **kwargs)

        event_definition = Gitlab::Tracking::EventDefinition.find(event_name) # see the example below
        event_definition.attributes[:tracking_classes].each do |tracking_class|
          tracking_class.track_event(event_name, additional_properties, **kwargs)
        end
      end
    end
  end
end

# Event config example
# ---
# description: Tracks when Web IDE is viewed
# internal_events: true
# action: web_ide_viewed
# etc....
# tracking_classes:
# - Gitlab::Tracking::AiTracking
