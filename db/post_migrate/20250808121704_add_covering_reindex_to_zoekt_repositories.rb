# frozen_string_literal: true

class AddCoveringReindexToZoektRepositories < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.3'

  INDEX_NAME = :idx_zoekt_repositories_covering_reindex
  TABLE_NAME = :zoekt_repositories

  def up
    add_concurrent_index(
      TABLE_NAME,
      %i[zoekt_index_id state],
      name: INDEX_NAME,
      include: %i[schema_version]
    )
  end

  def down
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_NAME)
  end
end
