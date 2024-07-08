# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveIdxProjectStatisticsRepositorySizeAndProjectIdSync < Gitlab::Database::Migration[2.2]
  milestone '17.2'
  disable_ddl_transaction!

  INDEX_NAME = 'index_project_statistics_on_repository_size_and_project_id'
  COLUMNS = %i[repository_size project_id]

  def up
    return unless should_run?

    remove_concurrent_index_by_name :project_statistics, name: INDEX_NAME
  end

  def down
    return unless should_run?

    add_concurrent_index :project_statistics, COLUMNS, name: INDEX_NAME
  end

  def should_run?
    Gitlab.com_except_jh?
  end
end
