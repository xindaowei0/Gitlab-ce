# frozen_string_literal: true

module Gitlab
  module Tracking
    class EventEligibilityChecker
      DUO_EVENTS = %w[
        request_documentation_search
      ].freeze

      def initialize
        @ai_framework_events = Gitlab::Tracking::EventDefinition.definitions.filter_map do |definition|
          product_group = definition.raw_attributes[:product_group]
          definition.action if product_group == 'ai_framework'
        end
      end

      def eligible?(event)
        product_usage_data_enabled? || duo_event?(event)
      end

      private

      def product_usage_data_enabled?
        Gitlab::CurrentSettings.product_usage_data_enabled?
      end

      def duo_event?(event_name)
        DUO_EVENTS.include?(event_name) || @ai_framework_events.include?(event_name)
      end
    end
  end
end
