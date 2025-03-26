# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddSharedNamespaceToWorkspacesAgentConfigs < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.11'

  def up
    with_lock_retries do
      add_column :workspaces_agent_configs, :shared_namespace, :text, null: true, default: '', if_not_exists: true
    end

    add_text_limit :workspaces_agent_configs, :shared_namespace, 63
  end

  def down
    with_lock_retries do
      add_column :workspaces_agent_configs, :shared_namespace, if_exists: true
    end
  end
end
