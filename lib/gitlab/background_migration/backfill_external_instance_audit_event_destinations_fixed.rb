# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # EE only migration Add a top-level documentation comment for the class
    class BackfillExternalInstanceAuditEventDestinationsFixed < BatchedMigrationJob
      feature_category :audit_events

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::BackfillExternalInstanceAuditEventDestinationsFixed.prepend_mod
