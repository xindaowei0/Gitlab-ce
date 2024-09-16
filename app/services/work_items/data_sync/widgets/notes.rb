# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Notes < Base
        def copy
          ::Notes::CopyService.new(current_user, work_item, target_work_item).execute
          ::Gitlab::Issuable::Clone::CopyResourceEventsService.new(current_user, work_item, target_work_item).execute
        end

        def cleanup
          # do it
        end
      end
    end
  end
end
