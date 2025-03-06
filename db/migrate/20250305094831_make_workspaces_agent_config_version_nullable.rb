# frozen_string_literal: true

class MakeWorkspacesAgentConfigVersionNullable < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    change_column_null :workspaces, :workspaces_agent_config_version, true
  end
end
