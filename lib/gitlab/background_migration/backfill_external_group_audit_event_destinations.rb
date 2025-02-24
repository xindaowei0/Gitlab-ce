# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillExternalGroupAuditEventDestinations < BatchedMigrationJob
      feature_category :audit_events

      def self.destination_category
        :http
      end

      def self.instance_level?
        false
      end

      def self.table_name
        :audit_events_external_audit_event_destinations
      end

      def perform
        # no-op, EE only migration
      end
    end
  end
end

Gitlab::BackgroundMigration::BackfillExternalGroupAuditEventDestinations.prepend_mod
