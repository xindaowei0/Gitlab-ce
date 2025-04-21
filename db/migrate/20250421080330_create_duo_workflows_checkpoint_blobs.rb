# frozen_string_literal: true

class CreateDuoWorkflowsCheckpointBlobs < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def change
    create_table :duo_workflows_checkpoint_blobs do |t|
      t.bigint :project_id, null: false, index: true
      t.bigint :workflow_checkpoint_id, null: false, index: true
      t.timestamps_with_timezone null: false
      t.text :thread_ts, null: false, limit: 255
      t.jsonb :checkpoint, null: false
      t.text :channel, null: false, limit: 255
      t.text :version, null: false, limit: 255
      t.text :blob_type, null: false, limit: 255
      t.text :data, null: false, limit: 10000
      t.index [:project_id, :workflow_checkpoint_id, :thread_ts], name: 'index_duo_workflows_checkpoint_blobs_pct'
    end
  end
end
