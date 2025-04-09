# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # The class to set default DPoP authentication enforced to manage api endpoints to false
    class UpdateRequireDpopForManageApiEndpointsNamespaceSettings < BatchedMigrationJob
      operation_name :update # This is used as the key on collecting metrics
      scope_to ->(relation) { relation.where(require_dpop_for_manage_api_endpoints: "true") }
      feature_category :system_access

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(require_dpop_for_manage_api_endpoints: false)
        end
      end
    end
  end
end
