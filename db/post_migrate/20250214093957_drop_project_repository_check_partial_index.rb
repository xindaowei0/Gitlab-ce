# frozen_string_literal: true

class DropProjectRepositoryCheckPartialIndex < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  TABLE_NAME = :projects
  INDEX_NAME = 'idx_project_repository_check_partial'
  COLUMN_NAMES = %i[repository_storage created_at]

  def up
    return unless Gitlab.com_except_jh?

    prepare_async_index_removal TABLE_NAME, COLUMN_NAMES, name: INDEX_NAME
  end

  def down
    return unless Gitlab.com_except_jh?

    unprepare_async_index TABLE_NAME, COLUMN_NAMES, name: INDEX_NAME
  end
end
