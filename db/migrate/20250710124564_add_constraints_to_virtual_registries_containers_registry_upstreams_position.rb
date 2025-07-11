# frozen_string_literal: true

class AddConstraintsToVirtualRegistriesContainersRegistryUpstreamsPosition < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.2'

  TABLE_NAME = :virtual_registries_containers_registry_upstreams
  GROUP_INDEX_NAME = 'idx_vreg_containers_reg_upst_on_group'
  REGISTRY_POSITION_INDEX_NAME = 'idx_vreg_containers_reg_upst_on_unique_reg_pos'
  REGISTRY_POSITION_CONSTRAINT_NAME = 'constraint_vreg_containers_reg_upst_on_unique_reg_pos'

  def up
    add_concurrent_index TABLE_NAME,
      [:group_id],
      name: GROUP_INDEX_NAME

    add_concurrent_index TABLE_NAME,
      [:registry_id, :position],
      name: REGISTRY_POSITION_INDEX_NAME,
      unique: true

    execute <<-SQL
      ALTER TABLE #{TABLE_NAME}
      ADD CONSTRAINT #{REGISTRY_POSITION_CONSTRAINT_NAME}
      UNIQUE USING INDEX #{REGISTRY_POSITION_INDEX_NAME}
      DEFERRABLE INITIALLY DEFERRED;
    SQL
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, name: GROUP_INDEX_NAME
    remove_concurrent_index_by_name TABLE_NAME, name: REGISTRY_POSITION_INDEX_NAME

    execute <<-SQL
      ALTER TABLE #{TABLE_NAME}
      DROP CONSTRAINT IF EXISTS #{REGISTRY_POSITION_CONSTRAINT_NAME};
    SQL
  end
end
