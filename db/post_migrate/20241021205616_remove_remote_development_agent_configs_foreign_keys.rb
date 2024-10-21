# frozen_string_literal: true

class RemoveRemoteDevelopmentAgentConfigsForeignKeys < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      remove_foreign_key :remote_development_agent_configs, column: :cluster_agent_id
    end

    with_lock_retries do
      remove_foreign_key :remote_development_agent_configs, column: :project_id
    end
  end

  def down
    add_concurrent_foreign_key :remote_development_agent_configs,
      :cluster_agents, column: :cluster_agent_id, on_delete: :cascade

    add_concurrent_foreign_key :remote_development_agent_configs,
      :projects, column: :project_id, on_delete: :cascade
  end
end
