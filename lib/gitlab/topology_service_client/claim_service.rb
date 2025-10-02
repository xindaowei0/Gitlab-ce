# frozen_string_literal: true

module Gitlab
  module TopologyServiceClient
    class ClaimService < BaseService
      THREAD_VARIABLE_NAME = :gitlab_topology_service_client_claim_service_last_outstanding_lease_uuid

      def self.last_outstanding_lease_uuid
        Thread.current.thread_variable_get(THREAD_VARIABLE_NAME)
      end

      def self.set_last_outstanding_lease_uuid(uuid)
        Thread.current.thread_variable_set(THREAD_VARIABLE_NAME, uuid)
      end

      def claim_and_commit(changes)
        lease = claim(changes)

        yield

        commit(lease)
      end

      def rollback
        # See why we're setting it to nil immediately in #commit
        lease_uuid = self.class.last_outstanding_lease_uuid
        self.class.set_last_outstanding_lease_uuid(nil)

        # Check `rollback_db_transaction` in:
        #   lib/gitlab/topology_service_client/claim_service.rb
        # For why we're checking if this is balanced or not.
        balanced_rollback = yield

        if balanced_rollback && lease_uuid # rubocop:disable Style/GuardClause: -- I think this is more clear
          # Test error here:
          # raise "Test error before RollbackUpdate"

          client.rollback_update(
            Gitlab::Cells::TopologyService::RollbackClaimUpdateRequest.new(
              lease: build_claim_lease(lease_uuid)
            )
          )
        end
      end

      def commit(lease)
        # Always set to nil even when we fail to commit, because when we're
        # calling this, we know we already committed to local database, and
        # in that case, this is considered done and we should move on. This
        # is to avoid interfering with the next transaction because we're
        # using thread local variable which is per connection. We're doing
        # this because the connection cannot access the lease otherwise.
        # If there does have errors while committing on Topology service,
        # we let the background process to handle it instead:
        # Commit and/or delete the local lease.
        self.class.set_last_outstanding_lease_uuid(nil)

        # Test error here:
        # raise "Test error after COMMIT before CommitUpdate"

        client.commit_update(
          Gitlab::Cells::TopologyService::CommitClaimUpdateRequest.new(
            lease: build_claim_lease(lease.uuid)
          )
        )

        # Test error here:
        # raise "Test error after CommitUpdate before deleting local lease"

        lease.destroy
      end

      private

      def claim(changes)
        # Test error here:
        # raise "Test error while BeginUpdate"

        response = client.begin_update(build_claim_request(changes))

        # Test error here:
        # raise "Test error after BeginUpdate before creating local lease"

        # We use a thread local variable to remember the last outstanding
        # lease because if there's any errors while we're committing to
        # local database, the connection object will roll back the changes
        # and there has to be a way to access the lease to roll it back.
        self.class.set_last_outstanding_lease_uuid(response.lease.uuid)

        ::Cells::OutstandingLease.create(uuid: response.lease.uuid)

        # Test error here:
        # raise "Test error after creating local lease"
      end

      # {
      #   ["users", 55]=>{
      #     "email"=>["", "test@example.com"],
      #     "username"=>[nil, "test"]
      #   },
      #   ["routes", 139]=>{
      #     "path"=>[nil, "test"]
      #   }
      # }
      def build_claim_request(changes)
        Gitlab::Cells::TopologyService::BeginClaimUpdateRequest.new(
          create_records: build_create_records(changes),
          destroy_records: build_destroy_records(changes),
          cell_id: cell_id
        )
      end

      def build_create_records(changes)
        changes.flat_map do |visit|
          visit.filter_map do |column, (_old_value, new_value)|
            if new_value # rubocop:disable Style/IfUnlessModifier -- I think this is more clear
              build_claim_data(visit.record, column, new_value)
            end
          end
        end
      end

      def build_claim_data(record, column, new_value)
        Gitlab::Cells::TopologyService::ClaimData.new(
          bucket: build_bucket(record, column, new_value),
          owner: build_owner(record),
          source: build_source(record)
        )
      end

      def build_bucket(record, column, value)
        Gitlab::Cells::TopologyService::ClaimBucket.new(
          {
            bucket_type: record.class.cells_unique_attributes.dig(column.to_sym, :type),
            bucket_value: value
          }
        )
      end

      # TODO: What if this record has more than one sharding keys?
      def build_owner(record)
        table, id = record.sharding_keys.first
        Gitlab::Cells::TopologyService::ClaimOwner.new(
          {
            owner_type: determine_owner_type_from_table(table),
            owner_id: id
          }
        )
      end

      def build_source(record)
        Gitlab::Cells::TopologyService::ClaimSource.new(
          {
            source_table: record.class.cells_source_table,
            source_record_id: record.id
          }
        )
      end

      def build_destroy_records(changes)
        changes.flat_map do |visit|
          visit.filter_map do |column, (old_value, _new_value)|
            if old_value.present? # rubocop:disable Style/IfUnlessModifier -- I think this is more clear
              build_bucket(visit.record, column, old_value)
            end
          end
        end
      end

      def build_claim_lease(uuid)
        Gitlab::Cells::TopologyService::ClaimLease.new(
          uuid: uuid,
          cell_id: cell_id
        )
      end

      def determine_owner_type_from_table(table)
        model_name = table.classify

        if Object.const_defined?(model_name)
          model_name.constantize
        else
          table.capitalize.constantize.const_get(model_name)
        end.cells_type
      end

      def service_class
        Gitlab::Cells::TopologyService::ClaimService::Stub
      end
    end
  end
end
