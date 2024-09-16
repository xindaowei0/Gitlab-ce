# frozen_string_literal: true

module WorkItems
  module DataSync
    class BaseCleanupDataService < ::BaseContainerService
      def initialize(work_item:, current_user: nil)
        @work_item = work_item
        @current_user = current_user
      end

      def execute
        @work_item.widgets.each do |widget|
          handler_class = widget.class.data_handler_class
          data_handler = handler_class&.new(work_item: work_item, target_work_item: nil, current_user: current_user)
          data_handler&.cleanup
        end
      end
    end
  end
end
