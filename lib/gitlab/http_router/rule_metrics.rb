# frozen_string_literal: true

module Gitlab
  module HttpRouter
    module RuleMetrics
      extend ActiveSupport::Concern

      include HttpRouter::RuleContext
      include Gitlab::Utils::StrongMemoize

      def increment_http_router_metrics
        context = http_router_rule_context
        increment_http_router_rule_counter(context[:http_router_rule_action], context[:http_router_rule_type])
      end

      private

      def increment_http_router_rule_counter(action, type)
        labels = { action: action, type: type }.compact_blank

        http_router_rule_counter.increment(labels) if labels.present?
      end

      def http_router_rule_counter
        name = :gitlab_http_router_rule_total
        comment = 'Total number of HTTP router rule invocations'

        ::Gitlab::Metrics.counter(name, comment)
      end
      strong_memoize_attr :http_router_rule_counter
    end
  end
end
