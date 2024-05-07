# frozen_string_literal: true

class RemovePagesWithNullProject < Gitlab::Database::Migration[2.2]
  milestone '17.0'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  BATCH_SIZE = 1000

  class PagesDomain < MigrationRecord
    self.table_name = 'pages_domains'
    include EachBatch
  end

  def up
    PagesDomain.where(project_id: nil).each_batch(of: BATCH_SIZE) do |batch|
      batch.delete_all
    end
  end

  def down
    # no-op
  end
end
