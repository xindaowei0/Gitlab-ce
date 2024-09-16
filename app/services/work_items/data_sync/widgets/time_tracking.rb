# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class TimeTracking < Base
        def copy
          target_work_item.run_after_commit_or_now do
            WorkItems::CopyTimelogsWorker.perform_async(work_item.id, target_work_item.id)
          end
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
