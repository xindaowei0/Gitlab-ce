# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class TimeTracking < Base
        def after_create_copy
          # copy time tracking data, e.g.
          # WorkItems::CopyTimelogsWorker.perform_async(work_item_id, target_work_item_id)
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
