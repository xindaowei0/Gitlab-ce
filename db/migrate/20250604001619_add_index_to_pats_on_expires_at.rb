# frozen_string_literal: true

class AddIndexToPatsOnExpiresAt < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.1'

  INDEX_NAME = 'index_personal_access_tokens_on_user_id_and_id_and_expires_at'

  def up
    add_concurrent_index( # rubocop:disable Migration/PreventIndexCreation -- PATs are not in the high traffic table list
      :personal_access_tokens, [:user_id, :id, :expires_at],
      where: 'impersonation IS false', name: INDEX_NAME
    )
  end

  def down
    remove_concurrent_index_by_name(:personal_access_tokens, INDEX_NAME)
  end
end
