# frozen_string_literal: true

class AddForeignKeyOnProjectIdToGpgTagSignatures < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :gpg_tag_signatures, :projects, column: :project_id, on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :gpg_tag_signatures, column: :project_id
    end
  end
end
