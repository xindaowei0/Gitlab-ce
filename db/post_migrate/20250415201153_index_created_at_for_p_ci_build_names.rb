# frozen_string_literal: true

class IndexCreatedAtForPCiBuildNames < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  include Gitlab::Database::PartitioningMigrationHelpers

  TABLE_NAME = :p_ci_build_names
  COLUMN_NAMES = [:created_at]
  INDEX_NAME = :index_p_ci_build_names_on_created_at

  disable_ddl_transaction!

  def up
    prepare_partitioned_async_index TABLE_NAME, COLUMN_NAMES, name: INDEX_NAME
  end

  def down
    unprepare_partitioned_async_index TABLE_NAME, INDEX_NAME
  end
end
