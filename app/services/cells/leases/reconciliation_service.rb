# frozen_string_literal: true

require 'google/protobuf/well_known_types'

module Cells
  module Leases
    class ReconciliationService
      # A lease is considered stale if not updated in the last 5 minutes
      LEASE_STALENESS_THRESHOLD = 5.minutes
      # Number of leases to process per batch when paginating through remote leases
      LIMIT = 100
      # Local leases older than 1 hour are forcibly deleted as orphaned
      ORPHANED_LEASE_CLEANUP_THRESHOLD = 1.hour

      TIMEOUT_IN_SECONDS = 1

      def initialize
        @claim_service = Gitlab::TopologyServiceClient::ClaimService.instance
        @processed_count = 0
        @committed_count = 0
        @rolled_back_count = 0
        @pending_count = 0
        @orphaned_count = 0
      end

      def execute
        reconcile_leases
        cleanup_orphaned_leases

        {
          processed: @processed_count,
          committed: @committed_count,
          rolled_back: @rolled_back_count,
          pending: @pending_count,
          orphaned: @orphaned_count
        }
      end

      private

      attr_reader :claim_service

      # Fetches all remote leases from the topology service and reconciles them with local state.
      # Uses cursor-based pagination to handle large numbers of leases efficiently.
      def reconcile_leases
        cursor = nil

        loop do
          response = claim_service.list_leases(cursor: cursor, limit: LIMIT, deadline: grpc_deadline)
          ts_leases = response.leases
          break if ts_leases.empty?

          # Fetch all relevant local leases in a single query for efficiency
          rails_leases = fetch_rails_leases(ts_leases)

          # Find leases that are only present on TS
          ts_only_leases = ts_leases.reject { |lease| rails_leases.include?(lease.uuid.value) }

          # Further categorize lost leases by staleness
          ts_lost_leases = ts_only_leases.select { |lease| lease.updated_at.to_time < LEASE_STALENESS_THRESHOLD.ago }

          # Reconcile each category
          @committed_count += commit_rails_leases(rails_leases.values)
          @rolled_back_count += rollback_lost_leases(ts_lost_leases)
          @processed_count += ts_leases.size

          # Active lost leases are counted as pending
          @pending_count += ts_only_leases.size - ts_lost_leases.size

          cursor = response.next
          break if cursor.blank?
        end
      end

      def commit_rails_leases(leases)
        committed_ids = []

        leases.each do |lease|
          lease.send_commit_update!(deadline: grpc_deadline)
          committed_ids << lease.id
        rescue StandardError => e
          track_error(e, lease.uuid)
        end

        Cells::OutstandingLease.delete(committed_ids)
      end

      def rollback_lost_leases(leases)
        leases.count do |lease|
          send_rollback_to_topology_service(lease.uuid)
          log_lease(lease, 'Rolled back stale lost lease')
          true
        rescue StandardError => e
          track_error(e, lease.uuid.value)
          false
        end
      end

      def fetch_rails_leases(leases)
        lease_uuid_values = leases.map { |lease| lease.uuid.value }
        Cells::OutstandingLease.by_uuid(lease_uuid_values).index_by(&:uuid)
      end

      def send_rollback_to_topology_service(lease_uuid)
        request = Gitlab::Cells::TopologyService::Claims::V1::RollbackUpdateRequest.new(
          lease_uuid: lease_uuid,
          cell_id: claim_service.cell_id
        )
        claim_service.rollback_update(request, deadline: grpc_deadline)
      end

      def cleanup_orphaned_leases
        cutoff_time = ORPHANED_LEASE_CLEANUP_THRESHOLD.ago
        Cells::OutstandingLease.updated_before(cutoff_time).each_batch(of: LIMIT) do |batch|
          lease_uuids = batch.map(&:id)
          Gitlab::AppLogger.info(message: "Clearing orphaned leases", uuids: lease_uuids)
          @orphaned_count += batch.delete_all
        end
      rescue StandardError => e
        track_error(e, nil)
      end

      def grpc_deadline
        GRPC::Core::TimeConsts.from_relative_time(TIMEOUT_IN_SECONDS)
      end

      def track_error(exception, uuid)
        Gitlab::ErrorTracking.track_exception(exception, feature_category: :cell, lease_uuid: uuid)
      end

      def log_lease(lease, message)
        Gitlab::AppLogger.info(
          message: message,
          lease_uuid: lease.uuid.value,
          lease_updated_at: lease.updated_at.to_time,
          staleness_duration: Time.current - lease.updated_at.to_time,
          cell_id: claim_service.cell_id,
          feature_category: :cell
        )
      end
    end
  end
end
