# frozen_string_literal: true

module Gitlab
  module InternalEvents
    module Types
      class Snowplow < SimpleDelegator
        def track
          Gitlab::Tracking.tracker.event(
            category,
            event_name,
            context: [snowplow_standard_context, snowplow_service_ping_context],
            **additional_properties
          )
        rescue StandardError => error
          Gitlab::ErrorTracking
            .track_and_raise_for_dev_exception(error, snowplow_category: category, snowplow_action: event_name)
        end

        def snowplow_standard_context
          Tracking::StandardContext.new(
            user: user,
            project_id: id(project),
            namespace_id: id(namespace),
            plan_name: namespace&.actual_plan_name,
            feature_enabled_by_namespace_ids: properties[:feature_enabled_by_namespace_ids],
            **custom_properties
          ).to_context
        end

        def snowplow_service_ping_context
          Tracking::ServicePingContext.new(
            data_source: :redis_hll,
            event: event_name
          ).to_context
        end
      end
    end
  end
end
