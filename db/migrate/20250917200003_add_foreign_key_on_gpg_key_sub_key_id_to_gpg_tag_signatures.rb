# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddForeignKeyOnGpgKeySubKeyIdToGpgTagSignatures < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :gpg_tag_signatures, :projects, column: :gpg_key_subkey_id, on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :gpg_tag_signatures, column: :gpg_key_subkey_id
    end
  end
end
