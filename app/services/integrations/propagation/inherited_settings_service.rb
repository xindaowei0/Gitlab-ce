# frozen_string_literal: true

module Integrations
  module Propagation
    class InheritedSettingsService
      def initialize(integration, default_integration)
        @integration = integration
        @default_integration = default_integration
      end

      def execute
        return error('Default integration not found.') unless default_integration

        integration.inherit_from_id = default_integration.id
        return error('Failed to update integration.') unless integration.save(context: :manual_change)

        BulkUpdateService.new(default_integration, [integration]).execute
        ServiceResponse.success(payload: integration)
      end

      private

      attr_reader :integration, :default_integration

      def error(message)
        ServiceResponse.error(message: message)
      end
    end
  end
end
