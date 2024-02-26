# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateRdNamespaceClusterAgentMappingsTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '16.10'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def up
    create_table :remote_development_namespace_cluster_agent_mappings do |t|
      t.timestamps_with_timezone null: false
      t.bigint :namespace_id, null: false
      t.bigint :cluster_agent_id, null: false
      t.bigint :creator_id, null: false
    end

    add_concurrent_foreign_key :remote_development_namespace_cluster_agent_mappings,
      :namespaces,
      column: :namespace_id,
      on_delete: :cascade
    add_concurrent_foreign_key :remote_development_namespace_cluster_agent_mappings,
      :cluster_agents,
      column: :cluster_agent_id,
      on_delete: :cascade
    add_concurrent_foreign_key :remote_development_namespace_cluster_agent_mappings,
      :users,
      column: :creator_id,
      on_delete: :nullify

    add_index :remote_development_namespace_cluster_agent_mappings,
      [:namespace_id, :cluster_agent_id], unique: true, name: "namespace_cluster_agent_index"
    # The indices below have been added for the sake of making 'ON CASCADE DELETE' faster for the involved
    # foreign key columns
    add_index :remote_development_namespace_cluster_agent_mappings, :cluster_agent_id, name: 'cluster_agent_index'
    add_index :remote_development_namespace_cluster_agent_mappings, :creator_id, name: 'creator_id_index'
  end

  def down
    drop_table :remote_development_namespace_cluster_agent_mappings
  end
end
