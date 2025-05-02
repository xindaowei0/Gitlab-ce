# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateWorkspaceAgentkStates < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def up
    create_table :workspace_agentk_states do |t|
      t.timestamps_with_timezone null: false
      t.bigint :workspace_id, null: false, index: true
      t.foreign_key :workspaces, column: :workspace_id, on_delete: :cascade, index: true
      t.jsonb :desired_config, null: false
    end
  end

  def down
    drop_table :workspace_agentk_states
  end
end
