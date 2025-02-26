# frozen_string_literal: true

module ActiveContext
  module Adapter
    class << self
      def current
        @current ||= load_adapter
      end

      private

      def load_adapter
        return false unless ActiveContext::Config.enabled?

        connection = ActiveContext.connection
        return nil unless connection

        adapter = connection.adapter_class
        return nil unless adapter

        adapter_klass = adapter.safe_constantize
        return nil unless adapter_klass

        options = connection.options
        adapter_klass.new(options)
      end
    end
  end
end
