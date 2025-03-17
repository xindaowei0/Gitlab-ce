# frozen_string_literal: true

class AddAllowUserRequestsToDuoWorkflowsWorkflows < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :duo_workflows_workflows, :allow_user_requests, :boolean, default: true, null: false
  end
end
