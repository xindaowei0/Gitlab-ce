# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # EE only migration
    class BackfillGoogleGroupAuditEventDestinationsFixed < BatchedMigrationJob
      feature_category :audit_events

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::BackfillGoogleGroupAuditEventDestinationsFixed.prepend_mod
