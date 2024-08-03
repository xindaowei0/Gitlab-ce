# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class RemoveVisualReviewBot < BatchedMigrationJob
      operation_name :delete_visual_review_bot
      scope_to ->(relation) { relation.where(user_type: 3) }
      feature_category :user_profile

      def perform
        ghost_user_id = User.where(user_type: 5).first&.id

        each_sub_batch do |sub_batch|
          # Your action on each sub_batch
          sub_batch.each do |user|
            # migrate the data
            update_user_achievements(user, ghost_user_id)
            update_issues(user, ghost_user_id)
            update_merge_requests(user, ghost_user_id)
            update_notes(user, ghost_user_id)
            update_abuse_reports(user, ghost_user_id)
            update_award_emoji(user, ghost_user_id)
            update_snippets(user, ghost_user_id)
            update_reviews(user, ghost_user_id)
            update_releases(user, ghost_user_id)

            user.delete
          end
        end
      end

      class User < ApplicationRecord
        self.table_name = :users
      end

      class UserAchievement < ApplicationRecord
        self.table_name = :user_achievements
      end

      class Issue < ApplicationRecord
        self.table_name = :issues
      end

      class MergeRequest < ApplicationRecord
        self.table_name = :merge_requests
      end

      class Note < ApplicationRecord
        self.table_name = :notes
      end

      class AbuseReport < ApplicationRecord
        self.table_name = :abuse_reports
      end

      class AwardEmoji < ApplicationRecord
        self.table_name = :award_emoji
      end

      class Snippet < ApplicationRecord
        self.table_name = :snippets
      end

      class Review < ApplicationRecord
        self.table_name = :reviews
      end

      class Release < ApplicationRecord
        self.table_name = :releases
      end

      def update_user_achievements(user, ghost_user_id)
        UserAchievement.where(awarded_by_user_id: user.id).update_all(awarded_by_user_id: ghost_user_id)
      end

      def update_issues(user, ghost_user_id)
        Issue.where(author_id: user.id).update_all(author_id: ghost_user_id)
        Issue.where(last_edited_by_id: user.id).update_all(last_edited_by_id: ghost_user_id)
      end

      def update_merge_requests(user, ghost_user_id)
        MergeRequest.where(author_id: user.id).update_all(author_id: ghost_user_id)
        MergeRequest.where(merge_user_id: user.id).update_all(merge_user_id: ghost_user_id)
      end

      def update_notes(user, ghost_user_id)
        Note.where(author_id: user.id).update_all(author_id: ghost_user_id)
      end

      def update_abuse_reports(user, ghost_user_id)
        AbuseReport.where(reporter_id: user.id).update_all(reporter_id: ghost_user_id)
      end

      def update_award_emoji(user, ghost_user_id)
        AwardEmoji.where(user_id: user.id).update_all(user_id: ghost_user_id)
      end

      def update_snippets(user, ghost_user_id)
        Snippet.where(author_id: user.id).update_all(author_id: ghost_user_id)
      end

      def update_reviews(user, ghost_user_id)
        Release.where(author_id: user.id).update_all(author_id: ghost_user_id)
      end
    end
  end
end
