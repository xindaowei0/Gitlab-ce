# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPlaceholderUsersDetailsFromSourceUsers < BatchedMigrationJob
      operation_name :backfill_placeholder_users_details_from_source_users
      feature_category :importers

      def perform
        each_sub_batch do |sub_batch|
          backfill_placeholder_user_details(sub_batch)
        end
      end

      private

      def backfill_placeholder_user_details(sub_batch)
        sub_batch.find_each do |source_user|
          next if source_user.placeholder_user_id.nil?
          next if placeholder_user_detail_exists?(source_user.placeholder_user_id)

          create_placeholder_user_detail(source_user)
        end
      end

      def placeholder_user_detail_exists?(placeholder_user_id)
        connection.exec_query(
          "SELECT 1 FROM import_placeholder_user_details WHERE placeholder_user_id = #{placeholder_user_id} LIMIT 1"
        ).any?
      end

      def create_placeholder_user_detail(source_user)
        organization_id = Namespace.find_by_id(source_user.namespace_id).organization_id

        connection.exec_query(<<~SQL)
          INSERT INTO import_placeholder_user_details (
            placeholder_user_id,
            namespace_id,
            organization_id,
            created_at,
            updated_at
          ) VALUES (
            #{source_user.placeholder_user_id},
            #{source_user.namespace_id},
            #{organization_id},
            NOW(),
            NOW()
          )
        SQL
      end
    end
  end
end
