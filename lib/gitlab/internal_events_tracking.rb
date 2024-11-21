# frozen_string_literal: true

module Gitlab
  module InternalEventsTracking
    extend ActiveSupport::Concern

    class_methods do
      def track_internal_event(event_name, event_args)
        Gitlab::InternalEvents.track_event(event_name, category: name, **event_args)
      end
    end

    included do
      delegate :track_internal_event, to: :class
    end
  end
end
