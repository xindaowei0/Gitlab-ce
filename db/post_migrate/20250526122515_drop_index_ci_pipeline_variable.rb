# frozen_string_literal: true

class DropIndexCiPipelineVariable < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  TABLE_NAME = :ci_pipeline_variables
  INDEX_NAME = :index_ad9d0b5002

  def up
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_NAME)
  end

  def down
    add_concurrent_index(TABLE_NAME, :project_id, name: INDEX_NAME)
  end
end
