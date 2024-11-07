# frozen_string_literal: true

class AddAgentPrivilegesToWorkflow < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :duo_workflows_workflows, :agent_privileges, :smallint, array: true, default: []
  end
end
