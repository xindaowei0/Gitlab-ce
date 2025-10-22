# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Claim for organization', feature_category: :cell do
  let(:organization) { build(:organization) }
  let(:claim_service) { Gitlab::TopologyServiceClient::ClaimService.instance }
  let(:deadline) { 10.seconds.from_now.to_i }
  let(:lease_uuid) { '3f736836-d767-4389-bc8c-ae1cf7eae116' }

  let(:metadata) do
    organization.__send__(
      :cells_claims_metadata_for,
      Organizations::Organization::CLAIMS_BUCKET_TYPE::ORGANIZATION_PATH,
      organization.path)
  end

  before do
    allow(GRPC::Core::TimeConsts).to receive(:from_relative_time)
      .and_return(deadline)
  end

  it 'claims path cleanly when created' do
    expect_begin_update
    expect_commit_update

    expect(organization.save).to be(true)
    expect(Cells::OutstandingLease.count).to eq(0)
  end

  context 'when begin_update fails' do
    it 'does not save anything' do
      expect_begin_update(success: false)

      expect { organization.save }.to raise_error(RuntimeError) # rubocop:disable Rails/SaveBang -- We're checking exceptions already
      expect(Organizations::Organization.count).to eq(0)
      expect(Cells::OutstandingLease.count).to eq(0)
    end
  end

  context 'when begin_update is successful but failing to commit' do
    it 'rolls back the lease created from begin_update' do
      expect_begin_update
      expect_abort_commit
      expect_rollback_update

      expect { organization.save }.to raise_error(RuntimeError) # rubocop:disable Rails/SaveBang -- We're checking exceptions already
      expect(Organizations::Organization.count).to eq(0)
      expect(Cells::OutstandingLease.count).to eq(0)
    end
  end

  context 'when commit_update fails' do
    it 'saves organization but leaves the outstanding lease' do
      expect_begin_update
      expect_commit_update(success: false)

      expect { organization.save }.to raise_error(RuntimeError) # rubocop:disable Rails/SaveBang -- We're checking exceptions already
      expect(Organizations::Organization.count).to eq(1)
      expect(Cells::OutstandingLease.count).to eq(1)
    end
  end

  def expect_begin_update(success: true)
    allow(organization).to receive(:cells_claims_save_changes)
      .and_wrap_original do |original, *args|
        # We delay defining this mock because only after saving we have
        # the id we can use for the metadata.
        mock = expect(claim_service).to receive(:begin_update).with(
          Gitlab::Cells::TopologyService::Claims::V1::BeginUpdateRequest.new(
            create_records: [metadata],
            destroy_records: [],
            cell_id: claim_service.cell_id
          ),
          deadline: deadline
        )

        if success
          mock.and_return(
            Gitlab::Cells::TopologyService::Claims::V1::BeginUpdateResponse.new(
              lease_uuid: Gitlab::Cells::TopologyService::Types::V1::UUID.new(
                value: lease_uuid)))
        else
          mock.and_raise(RuntimeError.new)
        end

        original.call(*args)
      end
  end

  def expect_commit_update(success: true)
    mock = expect(claim_service).to receive(:commit_update).with(
      Gitlab::Cells::TopologyService::Claims::V1::CommitUpdateRequest.new(
        lease_uuid: Gitlab::Cells::TopologyService::Types::V1::UUID.new(
          value: lease_uuid),
        cell_id: claim_service.cell_id),
      deadline: deadline
    )

    mock.and_raise(RuntimeError.new) unless success
  end

  def expect_rollback_update
    expect(claim_service).to receive(:rollback_update).with(
      Gitlab::Cells::TopologyService::Claims::V1::RollbackUpdateRequest.new(
        lease_uuid: Gitlab::Cells::TopologyService::Types::V1::UUID.new(
          value: lease_uuid),
        cell_id: claim_service.cell_id),
      deadline: deadline
    )
  end

  def expect_abort_commit
    expect_next_instance_of(Cells::TransactionRecord) do |instance|
      expect(instance).to receive(:before_committed!)
        .and_wrap_original do |original_method, *args|
          original_method.call(*args)
          raise 'Abort commit'
        end
    end
  end
end
