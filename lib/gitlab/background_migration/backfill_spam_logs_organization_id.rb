# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillSpamLogsOrganizationId < BackfillDesiredShardingKeyJob
      operation_name :backfill_spam_logs_organization_id
      feature_category :instance_resiliency
    end
  end
end
