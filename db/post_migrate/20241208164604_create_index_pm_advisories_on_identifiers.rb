# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateIndexPmAdvisoriesOnIdentifiers < Gitlab::Database::Migration[2.2]
  INDEX_NAME = 'index_pm_advisories_on_identifiers'
  disable_ddl_transaction!

  milestone '17.7'

  def up
    add_concurrent_index :pm_advisories, :identifiers, name: INDEX_NAME, using: :gin
  end

  def down
    remove_concurrent_index_by_name :pm_advisories, name: INDEX_NAME
  end
end
