# frozen_string_literal: true

class RequeueBackfillWorkspaceAgentkStates < Gitlab::Database::Migration[2.3]
  milestone '18.4'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main_org

  MIGRATION = "BackfillWorkspaceAgentkStates"
  BATCH_SIZE = 10_000
  SUB_BATCH_SIZE = 500
  DELAY_INTERVAL = 2.minutes

  # @return [Void]
  def up
    process_in_batches(batch_size: 10_000)
  end

  def process_in_batches(batch_size: 1000)
    ::Gitlab::BackgroundMigration::RemoteDevelopment::Models::BmWorkspace.reset_column_information
    ::Gitlab::BackgroundMigration::RemoteDevelopment::Models::BmWorkspaceAgent.reset_column_information
    ::Gitlab::BackgroundMigration::RemoteDevelopment::Models::BmWorkspaceAgentkState.reset_column_information
    ::Gitlab::BackgroundMigration::RemoteDevelopment::Models::BmWorkspaceAgentConfig.reset_column_information
    ::Gitlab::BackgroundMigration::RemoteDevelopment::Models::BmAgent.reset_column_information

    offset = 0

    loop do
      batch = BmWorkspace.limit(batch_size).offset(offset)
      break if batch.empty?

      processed_items = []

      batch.each do |workspace|
        result = BackgroundMigration::RemoteDevelopment::WorkspaceOperations::Create::DesiredConfig::BmMain.main(
          {
            params: {
              agent: workspace.agent
            },
            workspace: workspace,
            logger: logger
          }
        )
        raise "invalid desired_config" unless desired_config.valid?

        desired_config = result[:desired_config]

        processed_items << RemoteDevelopment::Models::BmWorkspaceAgentkState.new(
          {
            workspace_id: workspace.id,
            project_id: workspace.project_id,
            desired_config: desired_config.symbolized_desired_config_array
          },
          unique_by: :workspace_id
        )
      rescue StandardError => e
        ::Gitlab::BackgroundMigration::Logger.error("Error processing item #{item.id}: #{e.message}")
      end

      BmWorkspaceAgentkState.upsert_all(processed_items, unique_by: :workspace_id) if processed_items.any?

      offset += batch_size
    end
  end

  # @return [Void]
  def down
    delete_batched_background_migration(MIGRATION, :workspaces, :id, [])
    nil
  end
end
