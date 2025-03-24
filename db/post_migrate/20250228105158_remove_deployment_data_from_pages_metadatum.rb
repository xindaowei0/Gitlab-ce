# frozen_string_literal: true

class RemoveDeploymentDataFromPagesMetadatum < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    remove_column :project_pages_metadata, :deployed, :pages_deployment_id
  end

  def down
    add_column :project_pages_metadata, :deployed, :boolean, default: false, null: false
    add_column :project_pages_metadata, :pages_deployment_id, :integer, null: true

    add_concurrent_index(
      :project_pages_metadata,
      :project_id,
      name: 'index_project_pages_metadata_on_project_id_and_deployed_is_true',
      where: 'deployed = true'
    )
    add_concurrent_index(
      :project_pages_metadata,
      :pages_deployment_id,
      name: 'index_project_pages_metadata_on_pages_deployment_id'
    )
    add_concurrent_index(
      :project_pages_metadata,
      :project_id,
      name: 'index_on_pages_metadata_not_migrated',
      where: '(deployed = true) AND (pages_deployment_id IS NULL)'
    )
  end
end
