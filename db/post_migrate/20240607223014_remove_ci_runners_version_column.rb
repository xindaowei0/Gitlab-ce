# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveCiRunnersVersionColumn < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.1'

  INDEX_NAME = 'index_ci_runners_on_version'

  def up
    remove_concurrent_index :ci_runners, :version, name: INDEX_NAME
    remove_column :ci_runners, :version
  end

  def down
    add_column :ci_runners, :version, :string
    add_concurrent_index :ci_runners, :version, name: INDEX_NAME
  end
end
