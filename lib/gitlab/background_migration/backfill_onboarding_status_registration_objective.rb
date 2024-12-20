# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillOnboardingStatusRegistrationObjective < BatchedMigrationJob
      operation_name :backfill_onboarding_status_registration_objective # This is used as the key on collecting metrics
      feature_category :onboarding

      scope_to ->(relation) { relation.where.not(registration_objective: nil) }

      def perform
        each_sub_batch do |sub_batch|
          UserDetail
            .where(user: sub_batch)
            .where("(onboarding_status->'registration_objective') is null")
            .update_all(
              "onboarding_status = jsonb_set(
              	COALESCE(onboarding_status, '{}'::jsonb),'{registration_objective}',to_jsonb(
              		(SELECT registration_objective FROM user_details)
              	)
              )"
            )
        end
      end
    end
  end
end
