# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # EE only migration Add a top-level documentation comment for the class
    class BackfillAmazonInstanceAuditEventDestinationsFixed < BatchedMigrationJob
      feature_category :audit_events

      def perform; end
    end
  end
end

Gitlab::BackgroundMigration::BackfillAmazonInstanceAuditEventDestinationsFixed.prepend_mod
