# frozen_string_literal: true

module Cells
  class OutstandingLease < ApplicationRecord
    self.primary_key = :uuid

    before_commit :send_begin_update
    after_commit :send_commit_update
    after_rollback :send_rollback_update

    # TODO: hack to assign to current transaction
    # Figure out a better way to do this
    # Current? but what if nested transactions?
    # what is the transactions gets rolled back?
    def self.instance
      return unless Current.cells_claim_leases?
      return unless connection.current_transaction

      instance = connection.current_transaction.instance_variable_get(:@outstanding_lease_instance)
      return instance if instance

      OutstandingLease.new.tap do |instance|
        connection.current_transaction.instance_variable_set(:@outstanding_lease_instance, instance)
        connection.current_transaction.add_record(instance)
      end
    end

    def create_record(metadata)
      @create_records ||= []
      @create_records << metadata
      pp("create_record #{self.object_id} #{metadata}")
    end

    def destroy_record(metadata)
      @destroy_records ||= []
      @destroy_records << metadata
      pp("destroy_record #{self.object_id}  #{metadata}")
    end

    private

    def send_begin_update
      req = Gitlab::Cells::TopologyService::Claims::V1::BeginUpdateRequest.new(
        create_records: @create_records,
        destroy_records: @destroy_records,
        cell_id: claim_service.cell_id
      )

      pp("send_begin_update req #{req}")
      res = claim_service.begin_update(
        req
      )

      pp("send_begin_update res #{res.lease_uuid}")
      self.update!(uuid: res.lease_uuid.value)
    end

    def send_commit_update
      req = Gitlab::Cells::TopologyService::Claims::V1::CommitUpdateRequest.new(
        lease_uuid: Gitlab::Types::UUID.new(value: uuid),
        cell_id: claim_service.cell_id
      )

      claim_service.commit_update(
        req
      )
    end

    def send_rollback_update
      return unless uuid

      req = Gitlab::Cells::TopologyService::Claims::V1::RollbackUpdateRequest.new(
        lease_uuid: Gitlab::Types::UUID.new(value: uuid),
        cell_id: claim_service.cell_id
      )

      pp("send_rollback_update #{self.object_id} #{req}")

      claim_service.rollback_update(
        req
      )
    end

    def claim_service
      @claim_service ||= ::Gitlab::TopologyServiceClient::ClaimService.instance
    end
  end
end
