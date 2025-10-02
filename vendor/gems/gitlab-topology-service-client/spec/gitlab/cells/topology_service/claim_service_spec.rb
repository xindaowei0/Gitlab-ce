# frozen_string_literal: true

require "spec_helper"

require_relative "../../../shared_examples/common_service"

RSpec.describe Gitlab::Cells::TopologyService::ClaimService do
  include_examples "a common service"

  describe "#begin_update" do
    let(:service) { SetupServer.service_client(described_class) }
    let(:unknown_bucket) { Gitlab::Cells::TopologyService::ClaimRecord::Bucket::UNSPECIFIED }
    let(:unknown_model) { Gitlab::Cells::TopologyService::ParentRecord::ApplicationModel::UNSPECIFIED }
    let(:unknown_table) { Gitlab::Cells::TopologyService::OwnerRecord::Table::UNSPECIFIED }

    let(:create_records) { [claim_data] }
    let(:destroy_records) { [] }

    let(:begin_update_request) do
      Gitlab::Cells::TopologyService::BeginClaimUpdateRequest.new(
        create_records: create_records,
        destroy_records: destroy_records,
        cell_id: 2
      )
    end

    let(:valid_claim_data) do
      {
        bucket: {
          bucket_type: Gitlab::Cells::TopologyService::ClaimBucket::BucketType::ROUTES,
          bucket_value: "gitlab-org/gitlab"
        },
        owner: {
          owner_type: Gitlab::Cells::TopologyService::ClaimOwner::OwnerType::PROJECT,
          owner_id: 1
        },
        source: {
          source_table: Gitlab::Cells::TopologyService::ClaimSource::SourceTable::ROUTES,
          source_record_id: 3
        }
      }
    end

    context "when passing a valid claim data object" do
      let(:claim_data) do
        Gitlab::Cells::TopologyService::ClaimData.new(valid_claim_data)
      end

      it "returns response containing claim information" do
        metadata = {
          "x-client-runway-cc-subject-dn" =>
          "MDwxEDAOBgNVBAMMB0NFTEwtMiAxHDAaBgNVBAoME2MwMWoydDJ2NTYzYjU1bXN3eiAxCjAIBgNVBAsMATA="
        }
        begin_update_response = service.begin_update(begin_update_request, metadata: metadata)

        server_out = SetupServer.read_server_out_nonblock

        expect(server_out).to include(%("msg":"BeginUpdate"))
        expect(server_out).to include(%("create_records":[))

        expect(begin_update_response).to be_a Gitlab::Cells::TopologyService::BeginClaimUpdateResponse

        lease = begin_update_response.lease
        expect(lease.uuid).to match(/\A[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}\z/)
      end
    end
  end
end
