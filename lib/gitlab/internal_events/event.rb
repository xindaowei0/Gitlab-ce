# frozen_string_literal: true

module Gitlab
  module InternalEvents
    class Event
      DEFAULT_EVENT_TYPES = [
        Types::ServicePing,
        Types::Snowplow,
        Types::ApplicationInstrumentation,
        Types::EarlyAccessProgram
      ].freeze

      ADDITIONAL_PROPERTIES = {
        label: [String],
        property: [String],
        value: [Integer, Float]
      }.freeze

      attr_reader :event_name, :category, :user, :project, :namespace,
        :base_properties, :additional_properties, :custom_properties, :properties

      def initialize(event_name, category: nil, additional_properties: {}, **kwargs)
        @base_properties = kwargs
        @custom_properties = additional_properties.except(*ADDITIONAL_PROPERTIES.keys)
        @additional_properties = additional_properties.slice(*ADDITIONAL_PROPERTIES.keys)
        @properties = { **base_properties, **additional_properties, **custom_properties }

        @event_name = event_name.to_s
        @category = category || 'InternalEventTracking'
        @user = properties[:user]
        @project = properties[:project]
        @namespace = properties[:namespace] || (project.namespace if project.respond_to?(:namespace))
      end

      def track_event(excluded_classes: [])
        validate!

        (event_classes - excluded_classes).uniq.each do |event_class|
          event_class.new(self).track
        end
      rescue StandardError => e
        Gitlab::ErrorTracking.track_and_raise_for_dev_exception(
          e,
          event_name: event_name,
          additional_properties: { **additional_properties, **custom_properties },
          kwargs: base_properties.transform_values { |v| id(v) || v }
        )
        nil
      end

      def track
        raise NotImplementedError, "#{self} does not implement #{__method__}"
      end

      def event_definition
        Gitlab::Tracking::EventDefinition.find(event_name)
      end

      def event_classes
        Array(event_definition.to_h[:extra_tracking_classes]).map do |klass|
          constantize(klass)
        end + DEFAULT_EVENT_TYPES
      end

      def validate!
        validate_event!
        validate_base_properties!
        validate_additional_properties!
        validate_custom_properties!
      end

      def validate_event!
        return if Gitlab::Tracking::EventDefinition.internal_event_exists?(event_name)

        raise UnknownEventError, "Unknown event: #{event_name}"
      end

      def validate_base_properties!
        validate_property!(:user, User)
        validate_property!(:project, Project)
        validate_property!(:namespace, Namespaces::UserNamespace, Group)
      end

      def validate_additional_properties!
        ADDITIONAL_PROPERTIES.each do |key, allowed_classes|
          validate_property!(key, *allowed_classes)
        end
      end

      def validate_property!(key, *class_names)
        return if properties[key].nil?
        return if class_names.include?(properties[key].class)

        raise InvalidPropertyTypeError, "#{key} should be an instance of #{class_names.join(', ')}"
      end

      def validate_custom_properties!
        # skips label/property/value validation. To be done in a separate MR as we have some non-compliant definitions
        known_additional_properties = event_definition.to_h[:additional_properties] || {}
        unknown_properties = custom_properties.keys - known_additional_properties.keys

        return if unknown_properties.empty?

        raise InvalidPropertyError, "Unknown additional properties: #{unknown_properties.join(',')}"
      end

      def id(object)
        object.id if object.respond_to?(:id)
      end
    end
  end
end
