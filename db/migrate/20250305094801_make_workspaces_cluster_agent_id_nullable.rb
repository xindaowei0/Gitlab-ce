# frozen_string_literal: true

class MakeWorkspacesClusterAgentIdNullable < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    change_column_null :workspaces, :cluster_agent_id, true
  end
end
