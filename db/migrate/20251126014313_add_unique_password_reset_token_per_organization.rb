# frozen_string_literal: true

class AddUniquePasswordResetTokenPerOrganization < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.7'

  INDEX_NAME = 'index_users_on_organization_id_reset_password_token'

  # rubocop:disable Migration/PreventIndexCreation -- modifying an existing index to support Cells sharding
  def up
    add_concurrent_index :users, [:organization_id, :reset_password_token], unique: true, name: INDEX_NAME
  end

  def down
    remove_concurrent_index :users, [:organization_id, :reset_password_token], unique: true, name: INDEX_NAME
  end
  # rubocop:enable Migration/PreventIndexCreation
end
