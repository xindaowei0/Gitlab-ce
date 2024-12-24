# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateIndexOnCveInPmAdvisories < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.8'

  INDEX_NAME = 'index_pm_advisories_on_cve'

  def up
    add_concurrent_index :pm_advisories, :cve, unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :pm_advisories, INDEX_NAME
  end
end
