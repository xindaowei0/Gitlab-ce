# frozen_string_literal: true

require 'opentracing'

module Gitlab
  module Tracing
    class Graphql
      include Common

      attr_reader :enabled

      def initialize(enabled: true)
        @enabled = enabled
      end

      def measure(tags: {}, &block)
        return yield unless enabled

        name = "#{tags[:platform_key]}.#{tags[:key]}"
        span_tags = {
          'component' =>   'web',
          'span.kind' =>   'server',
        }.merge(tags.stringify_keys)

        in_tracing_span(operation_name: name, tags: span_tags, &block)
      end
    end
  end
end
