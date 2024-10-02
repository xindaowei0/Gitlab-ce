# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Assignees < Base
        def after_create
          return unless target_work_item.get_widget(:assignees)

          assignees_hash = work_item.assignee_ids.map do |user_id|
            { issue_id: target_work_item.id, user_id: user_id }
          end

          # rubocop:disable Gitlab/BulkInsert -- speed-up clone/move and we do not want to trigger AR callbacks
          ApplicationRecord.legacy_bulk_insert(IssueAssignee.table_name, assignees_hash)
          # rubocop:enable Gitlab/BulkInsert
        end

        def post_move_cleanup
          work_item.assignee_ids = []
        end
      end
    end
  end
end
