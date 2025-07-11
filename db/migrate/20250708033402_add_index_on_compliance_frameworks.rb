# frozen_string_literal: true

class AddIndexOnComplianceFrameworks < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.2'

  TABLE_NAME = :compliance_management_frameworks
  INDEX_NAME = 'index_compliance_management_frameworks_on_source_id'

  def up
    add_concurrent_index TABLE_NAME, :source_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, INDEX_NAME
  end
end
