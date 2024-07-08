# frozen_string_literal: true

class AddIndexOwaspTop10ForGroupLevelReports < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.2'

  INDEX_NAME = 'index_for_owasp_top_10_group_level_reports'

  def up
    add_concurrent_index :vulnerability_reads, [:owasp_top_10, :state, :report_type,
      :severity, :traversal_ids, :vulnerability_id], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :vulnerability_reads, INDEX_NAME
  end
end
