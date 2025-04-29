# frozen_string_literal: true

class RemoveIndexForCiBuildsOnUserIdAndCreatedAtAndTypeEqCiBuild < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '18.0'

  INDEX_NAME = 'index_ci_builds_on_user_id_and_created_at_and_type_eq_ci_build'
  TABLE_NAME = 'p_ci_builds'

  def up
    remove_concurrent_partitioned_index_by_name(TABLE_NAME, INDEX_NAME)
  end
end
