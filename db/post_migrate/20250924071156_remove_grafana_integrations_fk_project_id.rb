# frozen_string_literal: true

class RemoveGrafanaIntegrationsFkProjectId < Gitlab::Database::Migration[2.3]
  milestone '18.5'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'fk_rails_18d0e2b564'

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(
        :grafana_integrations,
        column: :project_id,
        on_delete: :cascade,
        name: CONSTRAINT_NAME
      )
    end
  end

  def down
    add_concurrent_foreign_key(
      :grafana_integrations,
      :projects,
      column: :project_id,
      on_delete: :cascade,
      name: CONSTRAINT_NAME
    )
  end
end
