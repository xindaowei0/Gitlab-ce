# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillFreeSharedRunnersMinutesLimit < BatchedMigrationJob
      operation_name :backfill_free_shared_runners_minutes_limit
      feature_category :consumables_cost_management

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::BackfillFreeSharedRunnersMinutesLimit.prepend_mod
