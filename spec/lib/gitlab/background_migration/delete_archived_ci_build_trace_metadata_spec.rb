# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DeleteArchivedCiBuildTraceMetadata, feature_category: :ci_scaling,
  migration: :gitlab_ci do
  let(:connection) { Ci::ApplicationRecord.connection }
  let(:builds_table) { partitioned_table(:p_ci_builds, database: :ci) }
  let(:job_artifacts_table) { partitioned_table(:p_ci_job_artifacts, database: :ci) }
  let(:trace_metadata_table) { table(:p_ci_build_trace_metadata, database: :ci, primary_key: :build_id) }

  before do
    4.times do
      job = builds_table.create!(partition_id: 100, project_id: 1)
      job_trace = job_artifacts_table.create!(partition_id: 100, project_id: 1, job_id: job.id, file_type: 3)

      # Starts with all successfully archived records
      trace_metadata_table.create!(
        partition_id: 100,
        build_id: job.id,
        trace_artifact_id: job_trace.id,
        archived_at: '2025-01-01',
        checksum: 'checksum',
        remote_checksum: 'checksum'
      )
    end
  end

  subject(:migration) do
    described_class.new(
      start_id: trace_metadata_table.minimum(:build_id),
      end_id: trace_metadata_table.maximum(:build_id),
      batch_table: :p_ci_build_trace_metadata,
      batch_column: :build_id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: connection
    )
  end

  describe '#perform' do
    let(:trace_metadata_record) { trace_metadata_table.first }

    it 'deletes all successfully archived records' do
      expect { migration.perform }
        .to change { trace_metadata_table.count }
        .from(4).to(0)
    end

    context 'when a record has a nil archived_at' do
      it 'does not delete that record' do
        trace_metadata_record.update!(archived_at: nil)

        expect { migration.perform }
          .to change { trace_metadata_table.count }
          .from(4).to(1)

        expect(trace_metadata_table.all).to contain_exactly(trace_metadata_record)
      end
    end

    context 'when a record has a nil remote_checksum' do
      it 'deletes that record' do
        trace_metadata_record.update!(remote_checksum: nil)

        expect { migration.perform }
          .to change { trace_metadata_table.count }
          .from(4).to(0)
      end
    end

    context 'when checksum and remote_checksum does not match' do
      it 'does not delete that record' do
        trace_metadata_record.update!(remote_checksum: 'different_checksum')

        expect { migration.perform }
          .to change { trace_metadata_table.count }
          .from(4).to(1)

        expect(trace_metadata_table.all).to contain_exactly(trace_metadata_record)
      end
    end
  end
end
