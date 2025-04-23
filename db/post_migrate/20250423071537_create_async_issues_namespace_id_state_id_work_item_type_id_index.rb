# frozen_string_literal: true

class CreateAsyncIssuesNamespaceIdStateIdWorkItemTypeIdIndex < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  INDEX_NAME = 'index_issues_on_namespace_id_work_item_type_id_state_id'

  def up
    prepare_async_index :issues, [:namespace_id, :work_item_type_id, :state_id], name: INDEX_NAME # rubocop:disable Migration/PreventIndexCreation -- We are trying to replace existing indexes
  end

  def down
    unprepare_async_index :issues, INDEX_NAME
  end
end
