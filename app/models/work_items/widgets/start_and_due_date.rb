# frozen_string_literal: true

module WorkItems
  module Widgets
    class StartAndDueDate < Base
      def self.quick_action_commands
        [:due, :remove_due_date]
      end

      def self.quick_action_params
        [:due_date]
      end

      def due_date
        work_item.due_date || dates_source&.due_date
      end

      def start_date
        work_item.start_date || dates_source&.start_date
      end

      def dates_source
        work_item&.dates_source
      end
    end
  end
end

WorkItems::Widgets::StartAndDueDate.prepend_mod
