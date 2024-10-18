# frozen_string_literal: true

module Gitlab
  module InternalEvents
    UnknownEventError = Class.new(StandardError)
    InvalidPropertyError = Class.new(StandardError)
    InvalidPropertyTypeError = Class.new(StandardError)

    # Tracks an internal event. This is the recommended entrypoint for internal events.
    # Requires a corresponding definition to exist in config/events or ee/config/events.
    #
    # Example usage:
    #
    #     include Gitlab::InternalEventsTracking
    #
    #     def update
    #       work_item.save!
    #
    #       track_internal_event(
    #         'save_work_item',
    #         user: current_user,
    #         project: issue.project,
    #         additional_properties: {
    #            label: work_item.name
    #         }
    #       )
    #     end
    #
    # param: event_name [String, Symbol] (required)
    # kwarg: category [String] default is the class name of the caller
    # kwarg: user [User]
    # kwarg: project [Project]
    # kwarg: namespace [Namespaces::UserNamespace, Group] default is project.namespace
    # kwarg: send_snowplow_event [Boolean] default is true
    # kwarg: additional_properties [Hash]
    #  --> label [String], property [String], value [Numeric], <anything> [Anything]
    def track_internal_event(event_name, event_args)
      Gitlab::InternalEvents.track_event(event_name, category: self.class.name, **event_args)
    end

    class << self
      # Tracks an internal event. Prefer Gitlab::InternalEventsTracking#track_internal_event where possible.
      #
      # param: event_name [String, Symbol]
      # kwarg: category [String] (optional) default is 'InternalEventTracking'
      # kwarg: user [User] (optional)
      # kwarg: project [Project] (optional)
      # kwarg: namespace [Namespaces::UserNamespace, Group] (optional) default is project.namespace
      # kwarg: send_snowplow_event [Boolean] (optional) default is true
      # kwarg: additional_properties [Hash] (optional)
      #  --> label [String], property [String], value [Numeric], <anything> [Anything]
      def track_event(event_name, send_snowplow_event: true, **event_args)
        excluded_classes = []

        unless send_snowplow_event
          excluded_classes << Types::Snowplow
          excluded_classes << Types::ApplicationInstrumentation
        end

        Gitlab::InternalEvents::Event.new(event_name, **event_args).track_event(excluded_classes: excluded_classes)
      end
    end
  end
end
