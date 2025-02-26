# frozen_string_literal: true

class IndexWorkItemDatesSourcesOnIssueIdDueDate < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  INDEX_NAME = 'index_wi_datessources_on_issue_id_and_due_date'

  def up
    add_concurrent_index :work_item_dates_sources, [:issue_id, :due_date], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :work_item_dates_sources, INDEX_NAME
  end
end
