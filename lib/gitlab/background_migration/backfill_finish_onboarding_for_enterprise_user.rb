# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillFinishOnboardingForEnterpriseUser < BatchedMigrationJob
      operation_name :backfill_finish_onboarding_for_enterprise_user # This is used as the key on collecting metrics
      feature_category :onboarding

      class UserDetail < ApplicationRecord
        self.table_name = :user_details

        belongs_to :user
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .joins("INNER JOIN user_details ON users.id = user_details.user_id")
            .where(onboarding_in_progress: true)
            .where.not(user_details: { enterprise_group_id: nil })
            .update_all(onboarding_in_progress: false)
        end
      end
    end
  end
end
