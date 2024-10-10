# frozen_string_literal: true

require 'gitlab/cells/topology_service'

module Gitlab
  module TopologyServiceClient
    class ClaimService
      attr_reader :object, :attribute

      def initialize(object, attribute)
        @object = object
        @attribute = attribute
      end

      def create_claim(dry_run: true)
        claim_details = Gitlab::Cells::TopologyService::ClaimDetails.new(valid_claim_details)
        create_claim_request = Gitlab::Cells::TopologyService::CreateClaimRequest.new(
          details: claim_details,
          dry_run: dry_run,
          batch_id: ""
        )
        client.create_claim(create_claim_request)
      end

      private

      def valid_claim_details
        {
          claim: {
            bucket: Gitlab::Cells::TopologyService::ClaimRecord::Bucket::ROUTES,
            value: object.send(attribute)
          },
          parent: {
            model: Gitlab::Cells::TopologyService::ParentRecord::ApplicationModel::PROJECT,
            id: 1
          },
          owner: {
            table: Gitlab::Cells::TopologyService::OwnerRecord::Table::ROUTES,
            id: 3
          }
        }
      end

      def client
        @client ||= Gitlab::Cells::TopologyService::ClaimService::Stub.new("localhost:9095", service_credentials)
      end

      def service_credentials
        return :this_channel_is_insecure # unless test_with_tls_or_mtls?

        # GRPC::Core::ChannelCredentials.new(
        #   File.read(root_path("tmp", "certs", "ca-cert.pem")),
        #   (File.read(root_path("tmp", "certs", "client-key.pem")) if test_with_mtls?),
        #   (File.read(root_path("tmp", "certs", "client-cert.pem")) if test_with_mtls?)
        # )
      end
    end
  end
end
