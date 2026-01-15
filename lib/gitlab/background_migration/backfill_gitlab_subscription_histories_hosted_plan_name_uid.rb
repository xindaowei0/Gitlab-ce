# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillGitlabSubscriptionHistoriesHostedPlanNameUid < BatchedMigrationJob
      operation_name :backfill_gitlab_subscription_histories_hosted_plan_name_uid
      feature_category :subscription_management

      def perform
        each_sub_batch do |sub_batch|
          connection.execute(
            <<~SQL
              UPDATE gitlab_subscription_histories
              SET hosted_plan_name_uid = CASE plans.name
                WHEN 'default' THEN 1
                WHEN 'free' THEN 2
                WHEN 'bronze' THEN 3
                WHEN 'silver' THEN 4
                WHEN 'premium' THEN 5
                WHEN 'gold' THEN 6
                WHEN 'ultimate' THEN 7
                WHEN 'ultimate_trial' THEN 8
                WHEN 'premium_trial' THEN 9
                WHEN 'ultimate_trial_paid_customer' THEN 10
                WHEN 'opensource' THEN 11
                WHEN 'early_adopter' THEN 12
              END
              FROM plans
              WHERE gitlab_subscription_histories.hosted_plan_id = plans.id
                AND gitlab_subscription_histories.id IN (#{sub_batch.select(:id).to_sql})
                AND gitlab_subscription_histories.hosted_plan_name_uid IS NULL
            SQL
          )
        end
      end
    end
  end
end
