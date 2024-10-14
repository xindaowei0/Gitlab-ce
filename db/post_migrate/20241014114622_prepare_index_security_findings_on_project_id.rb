# frozen_string_literal: true

class PrepareIndexSecurityFindingsOnProjectId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.5'
  disable_ddl_transaction!

  INDEX_NAME = 'index_security_findings_on_project_id'

  def up
    add_concurrent_partitioned_index :security_findings, :project_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_partitioned_index_by_name :security_findings, INDEX_NAME
  end
end
