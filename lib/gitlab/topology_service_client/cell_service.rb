# frozen_string_literal: true

require 'gitlab/cells/topology_service'

module Gitlab
  module TopologyServiceClient
    class CellService
      def get_cell_info
        raise NotImplementedError unless enabled?

        response = client.get_cell(Gitlab::Cells::TopologyService::GetCellRequest.new(cell_name: cell_name))
        response.cell_info
      rescue GRPC::NotFound
        nil
      end

      private

      def cell_name
        @cell_name ||= Gitlab.config.cell.name
      end

      def client
        @client ||= Gitlab::Cells::TopologyService::CellService::Stub.new(
          topology_service_address,
          service_credentials
        )
      end

      def service_credentials
        # mTls will be implemented later in Phase 5: https://gitlab.com/groups/gitlab-org/-/epics/14281
        :this_channel_is_insecure
      end

      def topology_service_address
        Gitlab.config.topology_service.address
      end

      def enabled?
        Gitlab.config.topology_service.respond_to?(:enabled) && Gitlab.config.topology_service.enabled &&
          Gitlab.config.cell.respond_to?(:name) && cell_name
      end
    end
  end
end
