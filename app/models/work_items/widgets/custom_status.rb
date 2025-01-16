# frozen_string_literal: true

module WorkItems
  module Widgets
    class CustomStatus < Base
      def self.quick_action_commands
        [:status]
      end

      def self.quick_action_params
        [:status_name]
      end

      # def self.process_quick_action_param(param_name, value)
      #   return super unless param_name == :todo_event

      #   { action: value == 'done' ? 'mark_as_done' : 'add' }
      # end

      NULLABLE_METHODS = %i[id to_global_id name icon_name color position].freeze

      NULLABLE_METHODS.each do |method_name|
        define_method(method_name) do
          current_status&.public_send(method_name)
        end
      end

      def current_status
        work_item&.current_status&.system_defined_status
      end
    end
  end
end
