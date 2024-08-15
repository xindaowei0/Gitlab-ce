# frozen_string_literal: true

class AddCiJobVariablesProjectIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  TABLE_NAME = :ci_job_variables
  COLUMN_NAME = :project_id

  def up
    add_concurrent_foreign_key(TABLE_NAME, :projects, column: COLUMN_NAME, on_delete: :cascade)
  end

  def down
    with_lock_retries do
      remove_foreign_key(TABLE_NAME, column: COLUMN_NAME)
    end
  end
end
