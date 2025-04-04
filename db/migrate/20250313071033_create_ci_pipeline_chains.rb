# frozen_string_literal: true

class CreateCiPipelineChains < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  def change
    create_table :ci_pipeline_chains do |t|
      t.text :sha, null: false, index: { unique: true }, limit: 255
      t.integer :ancestor_pipeline_ids, array: true, default: [], null: false
      t.bigint :partition_id, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
