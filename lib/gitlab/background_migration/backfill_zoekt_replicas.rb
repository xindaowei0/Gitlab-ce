# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillZoektReplicas < BatchedMigrationJob
      operation_name :backfill_zoekt_replicas
      scope_to ->(relation) { relation.where(zoekt_replica_id: nil) }
      feature_category :global_search

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |zkt_index|
            next if zkt_index.zoekt_replica_id.present?
            next if zkt_index.zoekt_enabled_namespace_id.nil?

            zkt_enabled_namespace = ::Search::Zoekt::EnabledNamespace.find(zkt_index.zoekt_enabled_namespace_id)
            zkt_replica = ::Search::Zoekt::Replica.for_enabled_namespace!(zkt_enabled_namespace)
            zkt_index.update!(zoekt_replica_id: zkt_replica.id)
          end
        end
      end
    end
  end
end
