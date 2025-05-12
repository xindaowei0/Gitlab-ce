# frozen_string_literal: true

module Gitlab
  module Tracking
    class EventEligibilityChecker
      include Gitlab::Utils::StrongMemoize
      def self.only_send_duo_events?
        snowplow_disabled = !Gitlab::CurrentSettings.snowplow_enabled?
        product_usage_data_disabled = !Gitlab::CurrentSettings.gitlab_product_usage_data_enabled?

        snowplow_disabled && product_usage_data_disabled
      end

      def self.internal_duo_events
        []
      end

      def eligible?(_event, _app_id = nil)
        if ::Feature.enabled?(:collect_product_usage_events, :instance)
          snowplow_enabled? || send_usage_data?
        else
          snowplow_enabled?
        end
      end

      private

      def snowplow_enabled?
        Gitlab::CurrentSettings.snowplow_enabled?
      end
      strong_memoize_attr :snowplow_enabled?

      def send_usage_data?
        Gitlab::CurrentSettings.gitlab_product_usage_data_enabled?
      end
      strong_memoize_attr :send_usage_data?
    end
  end
end

Gitlab::Tracking::EventEligibilityChecker.prepend_mod
