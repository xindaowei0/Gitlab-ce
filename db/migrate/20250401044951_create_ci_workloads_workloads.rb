# frozen_string_literal: true

class CreateCiWorkloadsWorkloads < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    # TODO: Should be partitioned per https://docs.gitlab.com/development/cicd/cicd_tables/
    create_table :ci_workloads_workloads, if_not_exists: true do |t|
      t.bigint :project_id, null: false, index: true

      # TODO: Composite foreign key to pipeline
      t.bigint :pipeline_id, null: false, index: true
      t.bigint :partition_id, null: false

      t.timestamps null: false
    end
  end

  def down
    drop_table :ci_workloads, if_exists: true
  end
end
