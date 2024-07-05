# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class MigrateEpicUserMentionsToIssueUserMentions < BatchedMigrationJob
      feature_category :team_planning
      operation_name :migrate_epic_user_mentions_to_issue_user_mentions

      class EpicUserMention < ApplicationRecord
        self.table_name = 'epic_user_mentions'
      end

      class IssueUserMention < ApplicationRecord
        self.table_name = 'issue_user_mentions'
      end

      class Epic < ApplicationRecord
        self.table_name = 'epics'
      end

      def perform
        each_sub_batch do |sub_batch|
          issue_user_mentions = sub_batch.map do |epic_user_mention|
            epic = Epic.find(epic_user_mention.epic_id)
            {
              issue_id: epic.work_item_id,
              mentioned_users_ids: epic_user_mention.mentioned_users_ids,
              mentioned_projects_ids: epic_user_mention.mentioned_projects_ids,
              mentioned_groups_ids: epic_user_mention.mentioned_groups_ids,
              note_id: epic_user_mention.note_id,
              group_id: epic_user_mention.group_id,
              created_at: Time.current,
              updated_at: Time.current
            }
          end

          IssueUserMention.insert_all!(issue_user_mentions)
        end
      end
    end
  end
end
