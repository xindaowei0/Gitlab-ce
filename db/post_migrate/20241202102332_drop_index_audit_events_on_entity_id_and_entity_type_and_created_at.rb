# frozen_string_literal: true

class DropIndexAuditEventsOnEntityIdAndEntityTypeAndCreatedAt < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  TABLE_NAME = :audit_events
  INDEX = 'index_audit_events_on_entity_id_and_entity_type_and_created_at'

  milestone '17.7'
  disable_ddl_transaction!

  def up
    remove_concurrent_partitioned_index_by_name TABLE_NAME, INDEX
  end

  def down
    add_concurrent_partitioned_index(
      TABLE_NAME,
      'entity_id, entity_type, created_at, id',
      name: INDEX
    )
  end
end
