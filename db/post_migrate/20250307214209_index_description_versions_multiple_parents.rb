# frozen_string_literal: true

class IndexDescriptionVersionsMultipleParents < Gitlab::Database::Migration[2.2]
  INDEX_NAME = 'tmp_idx_description_versions_multiple_parents'

  disable_ddl_transaction!
  milestone '17.10'

  def up
    add_concurrent_index :description_versions, # rubocop:disable Migration/PreventIndexCreation -- Temp index for sharding key creation
      :id,
      name: INDEX_NAME,
      where: '(num_nonnulls(issue_id, merge_request_id, epic_id) > 1)'
  end

  def down
    remove_concurrent_index :description_versions, :id, name: INDEX_NAME
  end
end
