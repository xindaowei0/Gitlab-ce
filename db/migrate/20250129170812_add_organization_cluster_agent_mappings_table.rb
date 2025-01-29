# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddOrganizationClusterAgentMappingsTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  TABLE_NAME = :organization_cluster_agent_mappings
  UNIQUE_ORGANIZATION_CLUSTER_AGENT_INDEX_NAME = "unique_organization_cluster_agent_mappings"

  def up
    create_table TABLE_NAME do |t|
      t.bigint :organization_id, null: false
      t.bigint :cluster_agent_id, null: false
      t.bigint :creator_id, null: true
    end

    add_index TABLE_NAME, [:organization_id, :cluster_agent_id],
      unique: true, name: UNIQUE_ORGANIZATION_CLUSTER_AGENT_INDEX_NAME

    add_reference TABLE_NAME, :organizations, index: true,
      foreign_key: { on_delete: :cascade }

    add_reference TABLE_NAME, :cluster_agents, index: true,
      foreign_key: { to_table: :users, on_delete: :cascade }

    add_concurrent_foreign_key TABLE_NAME, :users, column: :creator_id, on_delete: :nullify
  end

  def down
    drop_table TABLE_NAME
  end
end
