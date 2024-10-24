# frozen_string_literal: true

module Integrations
  module Instance
    class Integration < ApplicationRecord
      include Integrations::Base::Integration

      self.table_name = 'instance_integrations'

      def instance_level?
        true
      end

      def group_level?
        false
      end

      def project_level?
        false
      end
    end
  end
end
