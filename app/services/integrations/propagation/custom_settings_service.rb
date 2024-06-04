# frozen_string_literal: true

module Integrations
  module Propagation
    class CustomSettingsService
      def initialize(integration, attributes)
        @integration = integration
        @attributes = attributes
      end

      def execute
        return error('Integration not found.') unless integration

        attributes[:inherit_from_id] = nil
        integration.attributes = attributes

        if integration.save(context: :manual_change)
          ServiceResponse.success(payload: integration)
        else
          error('Failed to update integration.')
        end
      end

      private

      attr_reader :integration, :attributes

      def error(message)
        ServiceResponse.error(message: message)
      end
    end
  end
end
