# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class TimeTracking < Base
        def after_create
          return unless params[:operation] == :move
          return unless target_work_item.get_widget(:time_tracking)
          return if work_item.timelogs.empty?

          WorkItems::CopyTimelogsWorker.perform_async(work_item.id, target_work_item.id)
        end

        def post_move_cleanup
          # do it
        end
      end
    end
  end
end
