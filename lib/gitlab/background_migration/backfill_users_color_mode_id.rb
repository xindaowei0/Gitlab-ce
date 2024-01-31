# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # This migration populates the new `users.color_mode_id` column
    class BackfillUsersColorModeId < BatchedMigrationJob
      operation_name :update_all
      scope_to ->(relation) { relation.where(color_mode_id: nil) }

      feature_category :user_profile

      def perform
        each_sub_batch do |sub_batch|
          ApplicationRecord.connection.execute <<~SQL
            UPDATE users
            SET color_mode_id = 2, theme_id = 3
            WHERE users.theme_id = 11
            AND users.id IN (#{sub_batch.select(:id).to_sql})
          SQL
        end
      end
    end
  end
end
