# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillIncidentManagementPendingIssueEscalationsNamespaceId < BackfillDesiredShardingKeyJob
      operation_name :backfill_incident_management_pending_issue_escalations_namespace_id
      feature_category :incident_management
    end
  end
end
