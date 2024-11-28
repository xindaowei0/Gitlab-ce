# frozen_string_literal: true

class MakeClusterAgentIdNullable < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    change_column_null :workspaces, :cluster_agent_id, true
  end
end
