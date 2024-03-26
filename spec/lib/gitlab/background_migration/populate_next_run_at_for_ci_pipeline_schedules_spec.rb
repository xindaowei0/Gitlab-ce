# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable RSpec/FactoriesInMigrationSpecs -- can't reproduce a project repository otherwise
RSpec.describe Gitlab::BackgroundMigration::PopulateNextRunAtForCiPipelineSchedules,
  feature_category: :continuous_integration do
  let!(:pipeline_schedules) { create_list(:ci_pipeline_schedule, 10) }
  let!(:invalid_pipeline_schedules) { create_list(:ci_pipeline_schedule, 10) }
  let(:ci_pipeline_schedules_table) { table(:ci_pipeline_schedules, database: :ci) }
  let(:migration_attrs) do
    {
      start_id: ci_pipeline_schedules_table.minimum(:id),
      end_id: ci_pipeline_schedules_table.maximum(:id),
      batch_table: :ci_pipeline_schedules,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: Ci::ApplicationRecord.connection
    }
  end

  let!(:migration) { described_class.new(**migration_attrs) }

  before do
    # The before_save hook sets the schedule next_run_at when creating
    invalid_pipeline_schedules.each { |schedule| schedule.update_column(:next_run_at, nil) }
  end

  it 'populates nil next_run_at columns', :aggregate_failures do
    expect { migration.perform }.to change { Ci::PipelineSchedule.where(next_run_at: nil).count }
                                     .from(10)
                                     .to(0)
  end
end
# rubocop:enable RSpec/FactoriesInMigrationSpecs
