# frozen_string_literal: true

class CreateWorkspaceAgentConfigVersions < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def up
    create_table :workspace_agent_config_versions do |t| # rubocop:disable Migration/EnsureFactoryForTable -- version table should not be touched manually, it is managed by paper_trail
      t.text :item_type, null: false, limit: 255
      t.bigint :item_id, null: false
      t.text   :event, null: false, limit: 255
      t.text   :whodunnit, limit: 255
      t.jsonb     :object
      t.jsonb     :object_changes
      t.datetime_with_timezone :created_at
    end
    add_index :workspace_agent_config_versions, %i[item_type item_id]
  end

  def down
    drop_table :workspace_agent_config_versions
  end
end
