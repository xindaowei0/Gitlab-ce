# frozen_string_literal: true

class RemoveVisualReviewBot < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.3'

  class User < MigrationRecord
    self.table_name = 'users'
  end

  def up
    User.reset_column_information

    visual_review_bot_id = User.where(user_type: 3).first&.id
    ghost_id = User.where(user_type: 5).first&.id

    return unless visual_review_bot_id && ghost_id

    tables_to_update = [
      [:user_achievements, :awarded_by_user_id],
      [:issues, :author_id],
      [:issues, :last_edited_by_id],
      [:merge_requests, :author_id],
      [:merge_requests, :merge_user_id],
      [:notes, :author_id],
      [:abuse_reports, :reporter_id],
      [:award_emoji, :user_id],
      [:snippets, :author_id],
      [:reviews, :author_id],
      [:releases, :author_id]
    ]

    # Update all of the possible places where the bot might have performed an action

    tables_to_update.each do |table, field|
      update_column_in_batches(table, field, ghost_id) do |table, query|
        query.where(table[field].eq(visual_review_bot_id))
      end
    end

    update_column_in_batches(:user_achievements, :revoked_by_user_id, ghost_id) do |table, query|
      query.where(table[:revoked_at].not_eq(nil))
        .where(table[:revoked_by_user_id].eq(visual_review_bot_id))
    end

    # Delete the record itself
    visual_review_bot = User.find(visual_review_bot_id)

    visual_review_bot.destroy
  end

  def down
    # noop - this is a data migration and can't be reversed
  end
end
