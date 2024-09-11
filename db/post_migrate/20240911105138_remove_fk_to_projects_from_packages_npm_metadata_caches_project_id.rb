# frozen_string_literal: true

class RemoveFkToProjectsFromPackagesNpmMetadataCachesProjectId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.4'

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(:packages_npm_metadata_caches, :projects, name: 'fk_ada23b1d30')
    end
  end

  def down
    add_concurrent_foreign_key(
      :packages_npm_metadata_caches,
      :projects,
      name: 'fk_ada23b1d30',
      column: :project_id,
      target_column: :id,
      on_delete: :nullify
    )
  end
end
