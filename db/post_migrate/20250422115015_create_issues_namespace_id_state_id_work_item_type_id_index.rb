# frozen_string_literal: true

class CreateIssuesNamespaceIdStateIdWorkItemTypeIdIndex < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  disable_ddl_transaction!

  INDEX_NAME = 'index_issues_on_namespace_id_work_item_type_id_state_id'

  def up
    add_concurrent_index :issues, [:namespace_id, :work_item_type_id, :state_id], name: INDEX_NAME # rubocop:disable Migration/PreventIndexCreation -- We are trying to replace existing indexes
  end

  def down
    remove_concurrent_index_by_name :issues, name: INDEX_NAME
  end
end
