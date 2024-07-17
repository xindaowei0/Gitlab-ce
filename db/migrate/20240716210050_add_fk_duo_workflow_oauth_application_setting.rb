# frozen_string_literal: true

class AddFkDuoWorkflowOauthApplicationSetting < Gitlab::Database::Migration[2.2]
  milestone '17.3'
  disable_ddl_transaction!

  INDEX_NAME = 'index_application_settings_duo_workflow_oauth_application_id'

  def up
    add_concurrent_index :application_settings, :duo_workflow_oauth_application_id, name: INDEX_NAME
    add_concurrent_foreign_key :application_settings, :oauth_applications,
      column: :duo_workflow_oauth_application_id,
      on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :application_settings, column: :duo_workflow_oauth_application_id
    end
    remove_concurrent_index_by_name :application_settings, INDEX_NAME
  end
end
