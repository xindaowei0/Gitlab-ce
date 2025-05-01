# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddKnowledgeGraph < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  # TODO: very rough tables for knowledge graph
  # add same constraints and foreign keys as for zoekt

  def change
    create_table :knowledge_graph_enabled_repositories do |t|
      t.bigint :project_id, null: true
      t.bigint :project_identifier, null: false
      t.timestamps_with_timezone null: false
      t.datetime_with_timezone :indexed_at
      t.integer :state, null: false, default: 0, limit: 2
      t.index :state, name: 'index_graph_repo_on_state'
      t.index :project_id, name: 'index_graph_repo_on_project_id'
      # t.check_constraint CONSTRAINT_QUERY, name: CONSTRAINT_NAME
    end

    create_table :knowledge_graph_tasks do |t|
      t.bigint :partition_id, null: false, default: 1
      t.bigint :zoekt_node_id, null: false
      t.bigint :knowledge_graph_replica_id, null: false
      t.bigint :project_identifier, null: false # sharding key
      t.datetime_with_timezone :perform_at, null: false, default: -> { 'NOW()' }
      t.timestamps_with_timezone null: false
      t.integer :state, null: false, default: 0, limit: 2
      t.integer :task_type, null: false, limit: 2
      t.integer :retries_left, null: false, default: 5, limit: 2
      t.index :state
      t.index :knowledge_graph_replica_id, name: 'index_graph_tasks_on_replica_id'
      t.index [:zoekt_node_id, :state, :perform_at], name: 'index_graph_tasks_on_node_id_and_state_and_perform_at', using: :btree
      # t.check_constraint CONSTRAINT_QUERY, name: CONSTRAINT_NAME
    end

    create_table :knowledge_graph_replicas do |t|
      t.bigint :knowledge_graph_enabled_repository_id, null: false
      t.bigint :zoekt_node_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :state, null: false, default: 0, limit: 2
      t.index :state
    end
  end
end
