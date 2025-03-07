# frozen_string_literal: true

class RemoveReplicasWithEvictedIndices < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.10'
  BATCH_SIZE = 500

  def up
    sql = "state = #{Search::Zoekt::Index.states[:evicted]} AND zoekt_replica_id IS NOT NULL"
    batch_scope = ->(model) { model.where(sql) }

    each_batch(:zoekt_indices, scope: batch_scope, of: BATCH_SIZE) do |batch|
      zoekt_replica_ids = batch.pluck(:zoekt_replica_id)
      ::Search::Zoekt::Replica.id_in(zoekt_replica_ids).delete_all
    end
  end

  def down
    # no-op
  end
end
