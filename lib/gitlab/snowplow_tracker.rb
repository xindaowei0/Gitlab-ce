# frozen_string_literal: true

require 'snowplow-tracker'

module Gitlab
  module SnowplowTracker
    NAMESPACE = 'cf'

    class << self
      def track_event(category, action, label: nil, property: nil, value: nil, context: nil)
        tracker&.track_struct_event(category, action, label, property, value, context, Time.now.to_i)
      end

      def client_options(group)
        ret = {
          namespace: NAMESPACE,
          hostname: Gitlab::CurrentSettings.snowplow_collector_hostname,
          cookieDomain: Gitlab::CurrentSettings.snowplow_cookie_domain,
          # TODO: rename snowplow_site_id to snowplow_app_id
          appId: Gitlab::CurrentSettings.snowplow_site_id,
        }

        if Feature.enabled?(:additional_snowplow_tracking, group)
          ret[:features] = {
            pageTracking: true,
            activityTracking: true,
          }
        end

        ret
      end

      private

      def tracker
        return unless enabled?

        @tracker ||= ::SnowplowTracker::Tracker.new(emitter, subject, NAMESPACE, Gitlab::CurrentSettings.snowplow_site_id)
      end

      def subject
        ::SnowplowTracker::Subject.new
      end

      def emitter
        ::SnowplowTracker::Emitter.new(Gitlab::CurrentSettings.snowplow_collector_hostname)
      end

      def enabled?
        Gitlab::CurrentSettings.snowplow_enabled?
      end
    end
  end
end
