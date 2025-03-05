# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillFinishOnboardingForGroupSaml < BatchedMigrationJob
      operation_name :backfill_finish_onboarding_for_group # This is used as the key on collecting metrics
      feature_category :onboarding

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .where(onboarding_in_progress: true)
            .joins("INNER JOIN identities ON users.id = identities.user_id")
            .where("identities.provider = 'group_saml'")
            .update_all(onboarding_in_progress: false)
        end
      end
    end
  end
end
