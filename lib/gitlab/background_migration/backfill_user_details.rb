# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillUserDetails < BatchedMigrationJob
      operation_name :backfill_user_details # This is used as the key on collecting metrics
      feature_category :acquisition

      class UserDetail < ApplicationRecord
        self.table_name = :user_details

        belongs_to :user
      end

      def perform
        each_sub_batch do |sub_batch|
          ids_with_records = UserDetail.where(user_id: sub_batch).pluck(:user_id)
          records_need_created_for_user_ids = sub_batch.ids - ids_with_records

          user_details_attributes = records_need_created_for_user_ids.map do |user_id|
            {
              user_id: user_id
            }
          end

          UserDetail.upsert_all(user_details_attributes, returning: false)
        end
      end
    end
  end
end
