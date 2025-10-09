# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddConcurrentIndexToPoolRepositoriesOnOrganizationId < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.5'

  INDEX_NAME = 'index_pool_repositories_on_organization_id'

  def up
    add_concurrent_index :pool_repositories, :organization_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :pool_repositories, INDEX_NAME
  end
end
