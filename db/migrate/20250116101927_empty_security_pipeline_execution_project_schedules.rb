# frozen_string_literal: true

class EmptySecurityPipelineExecutionProjectSchedules < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class PipelineExecutionProjectSchedule < MigrationRecord
    self.table_name = 'security_pipeline_execution_project_schedules'
  end

  def up
    PipelineExecutionProjectSchedule.delete_all
  end

  def down
    # no-op
  end
end
