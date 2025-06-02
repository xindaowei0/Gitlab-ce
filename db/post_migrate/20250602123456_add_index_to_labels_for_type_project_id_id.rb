# frozen_string_literal: true

class AddIndexToLabelsForTypeProjectIdId < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  TABLE_NAME = :labels
  INDEX_COLUMNS = [:type, :project_id, :id]
  INDEX_NAME = 'idx_labels_type_project_id_id'

  def up
    add_concurrent_index TABLE_NAME, INDEX_COLUMNS, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, name: INDEX_NAME
  end
end
