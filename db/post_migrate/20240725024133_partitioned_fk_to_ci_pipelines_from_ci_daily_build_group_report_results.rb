# frozen_string_literal: true

class PartitionedFkToCiPipelinesFromCiDailyBuildGroupReportResults < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  TABLE_NAME = :ci_daily_build_group_report_results
  FK_NAME = :fk_rails_ee072d13b3_p
  COLUMNS = [:partition_id, :last_pipeline_id]

  def up
    validate_foreign_key(TABLE_NAME, COLUMNS, name: FK_NAME)
  end

  def down
    # no-op
  end
end
