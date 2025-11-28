# frozen_string_literal: true

class BackfillBulkImportBatchTrackersShardingKeys < Gitlab::Database::Migration[2.3]
  milestone '18.7'
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  BATCH_SIZE = 1000

  def up
    batch_trackers = define_batchable_model('bulk_import_batch_trackers')

    batch_trackers
      .where('num_nonnulls(namespace_id, organization_id, project_id) != 1')
      .each_batch(of: BATCH_SIZE) do |batch|
      batch.update_all('updated_at = updated_at')
    end
  end

  def down
    # no-op
  end
end
