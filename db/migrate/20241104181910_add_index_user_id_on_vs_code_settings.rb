# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddIndexUserIdOnVsCodeSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  INDEX_NAME = 'index_vscode_settings_on_user_id'
  PREVIOUS_INDEX_NAME = 'unique_user_id_and_setting_type'

  def up
    remove_concurrent_index_by_name :vs_code_settings, name: PREVIOUS_INDEX_NAME
    add_concurrent_index :vs_code_settings, [:user_id], name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :vs_code_settings, name: INDEX_NAME
    add_concurrent_index :vs_code_settings, [:user_id, :setting_type], name: PREVIOUS_INDEX_NAME, unique: true
  end
end
