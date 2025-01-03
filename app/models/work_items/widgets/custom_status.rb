# frozen_string_literal: true

module WorkItems
  module Widgets
    class CustomStatus < Base
      include GlobalID::Identification

      def id
        '10'
      end

      def name
        'Custom Status'
      end

      def icon_name
        'custom_status icon'
      end
    end
  end
end
