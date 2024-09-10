# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DeleteOrphanedBuildRecords, feature_category: :continuous_integration, migration: :gitlab_ci do
  let!(:regular_pipeline) { table(:ci_pipelines, database: :ci).create!(id: 1, project_id: 600, partition_id: 100) }
  let!(:deleted_pipeline) { table(:ci_pipelines, database: :ci).create!(id: 2, project_id: 600, partition_id: 100) }

  let!(:regular_build) do
    described_class::CiBuild.create!(partition_id: 100, project_id: 600, commit_id: regular_pipeline.id)
  end

  # Since the now-functional FK constraints prevent us from creating orphaned build records,
  # we can stub the CiPipeline finder method to behave as if the Pipeline doesn't exist.
  let!(:orphaned_build) do
    described_class::CiBuild.create!(partition_id: 100, project_id: 600, commit_id: deleted_pipeline.id).tap do |orphan|
      allow(described_class::CiPipeline)
        .to receive(:id_in).with(array_including(regular_build.commit_id, orphan.commit_id))
        .and_return(Ci::Pipeline.where(id: [regular_build.commit_id]))
    end
  end

  describe '#perform' do
    subject(:migration) do
      described_class.new(
        start_id: 1,
        end_id: 1_000_000_000,
        batch_table: :p_ci_builds,
        batch_column: :commit_id,
        sub_batch_size: 100,
        pause_ms: 0,
        connection: ::Ci::ApplicationRecord.connection
      )
    end

    it 'deletes from p_ci_builds where commit_id has no related record at p_ci_pipelines.id', :aggregate_failures do
      expect { migration.perform }.to change { described_class::CiBuild.count }.from(2).to(1)

      expect(regular_build.reload).to be_persisted
      expect { orphaned_build.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
