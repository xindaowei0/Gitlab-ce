# frozen_string_literal: true

class AddProjectFkToAgentInstanceAuthorizations < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  def up
    add_concurrent_foreign_key :agent_instance_authorizations, :projects, column: :project_id
  end

  def down
    with_lock_retries do
      remove_foreign_key :agent_instance_authorizations, column: :project_id
    end
  end
end
