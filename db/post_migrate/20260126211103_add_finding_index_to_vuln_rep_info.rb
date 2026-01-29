# frozen_string_literal: true

class AddFindingIndexToVulnRepInfo < Gitlab::Database::Migration[2.3]
  DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = ['20251215165934']
  INDEX_NAME = 'index_vuln_rep_info_on_vulnerability_occurrence_id'
  milestone '18.9'

  disable_ddl_transaction!

  def up
    add_concurrent_index :vulnerability_representation_information, :vulnerability_occurrence_id,
      unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :vulnerability_representation_information, INDEX_NAME
  end
end
