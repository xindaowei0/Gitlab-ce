# frozen_string_literal: true

class AsyncRemovePagesDeploymentsDeletedAtIndex < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  INDEX_NAME = 'pages_deployments_deleted_at_index'
  COLUMNS = [:id, :project_id, :path_prefix]

  # TODO: Index to be destroyed synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/530467
  def up
    prepare_async_index_removal :pages_deployments, COLUMNS, name: INDEX_NAME
  end

  def down
    unprepare_async_index :pages_deployments, COLUMNS, name: INDEX_NAME
  end
end
