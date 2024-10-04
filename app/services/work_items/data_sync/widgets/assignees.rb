# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Assignees < Base
        def after_create
          return unless target_work_item.get_widget(:assignees)

          bulk_insert(::IssueAssignee.table_name, copyable_data(work_item.assignee_ids))
        end

        def post_move_cleanup
          work_item.assignee_ids = []
        end

        private

        def copyable_data(assignee_ids)
          assignee_ids.map do |user_id|
            {
              issue_id: target_work_item.id,
              user_id: user_id
            }
          end
        end
      end
    end
  end
end
