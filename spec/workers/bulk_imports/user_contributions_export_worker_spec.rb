# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::UserContributionsExportWorker, :freeze_time, feature_category: :importers do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }

  let(:job_args) { [project.id, project.class.name, user.id] }
  let(:current_time) { Time.current }
  let(:worker) { described_class.new }

  describe '#perform' do
    it_behaves_like 'an idempotent worker' do
      before do
        allow(described_class).to receive(:perform_in).twice
      end

      shared_examples 'user contributions are still being cached during export' do
        it 'does not begin exporting user contributions' do
          perform_multiple(job_args)

          user_contributions_export = project.bulk_import_exports.find_by(relation: 'user_contributions')
          expect(user_contributions_export).to be_nil
        end

        it 're-enqueues itself' do
          expect(described_class).to receive(:perform_in).with(20.seconds, *job_args, current_time).twice

          perform_multiple(job_args)
        end
      end

      shared_examples 'user contributions are incomplete due to export failure' do
        it 'does not begin exporting user contributions' do
          perform_multiple(job_args)

          user_contributions_export = project.bulk_import_exports.find_by(relation: 'user_contributions')
          expect(user_contributions_export).to be_nil
        end

        it 'does not re-enqueue itself' do
          expect(described_class).not_to receive(:perform_in)

          perform_multiple(job_args)
        end

        it 'logs an error' do
          logger = Gitlab::Export::Logger.build
          allow(Gitlab::Export::Logger).to receive(:build).and_return(logger)

          expect(logger).to receive(:error).with(
            hash_including(
              importer: 'gitlab_migration',
              project_id: project.id,
              project_name: project.name,
              project_path: project.full_path
            )
          ).twice

          perform_multiple(job_args)
        end
      end

      shared_examples 'user contributions export is started' do
        it 'begins exporting user contributions' do
          perform_multiple(job_args)

          user_contributions_export = project.bulk_import_exports.find_by(relation: 'user_contributions')
          expect(user_contributions_export).to be_present
        end

        it 'does not re-enqueue itself' do
          expect(described_class).not_to receive(:perform_in)

          perform_multiple(job_args)
        end
      end

      context 'when all exports have finished or failed' do
        let!(:issues_export) { create(:bulk_import_export, :finished, project: project, relation: 'issues') }
        let!(:merge_requests_export) do
          create(:bulk_import_export, :failed, project: project, relation: 'merge_requests')
        end

        it_behaves_like 'user contributions export is started'
      end

      context 'when an export relating to users is still incomplete' do
        let!(:issues_export) { create(:bulk_import_export, :finished, project: project, relation: 'issues') }
        let!(:merge_requests_export) do
          create(:bulk_import_export, :started, project: project, relation: 'merge_requests')
        end

        it_behaves_like 'user contributions are still being cached during export'
      end

      context 'when an export not relating to users is still incomplete' do
        let!(:labels_export) { create(:bulk_import_export, :started, project: project, relation: 'labels') }

        it_behaves_like 'user contributions export is started'
      end

      context 'when some exports relating to users and some not relating to users are still incomplete' do
        let!(:issues_export) { create(:bulk_import_export, :started, project: project, relation: 'issues') }
        let!(:labels_export) { create(:bulk_import_export, :started, project: project, relation: 'labels') }

        it_behaves_like 'user contributions are still being cached during export'
      end

      context 'when no exports have been created yet' do
        it_behaves_like 'user contributions are still being cached during export'

        context 'and no exports have been created for more than 6 hours' do
          let(:job_args) { [project.id, project.class.name, user.id, current_time - 7.hours] }

          it_behaves_like 'user contributions are incomplete due to export failure'
        end
      end
    end
  end

  describe '#exports_still_processing?' do
    before do
      worker.instance_variable_set(:@portable, project)
      worker.instance_variable_set(:@user_id, user.id)
      worker.instance_variable_set(:@enqueued_at, current_time)
    end

    context 'when there are no exports' do
      it 'returns true' do
        expect(worker.send(:exports_still_processing?)).to be true
      end
    end

    context 'when there are started exports' do
      context 'with exports having user contributions' do
        let(:issues_export) { create(:bulk_import_export, :started, project: project, relation: 'issues') }

        context 'when export is not stale' do
          before do
            issues_export.update!(updated_at: 1.hour.ago)
          end

          it 'returns true' do
            expect(worker.send(:exports_still_processing?)).to be true
          end
        end

        context 'when export is stale' do
          before do
            issues_export.update!(updated_at: 7.hours.ago)
          end

          it 'returns false' do
            expect(worker.send(:exports_still_processing?)).to be false
          end
        end
      end

      context 'with exports not having user contributions' do
        let!(:labels_export) do
          create(:bulk_import_export, :started, project: project, relation: 'labels')
        end

        it 'returns false' do
          expect(worker.send(:exports_still_processing?)).to be false
        end
      end

      context 'with multiple exports having mixed user contributions status' do
        let(:issues_export) do
          create(:bulk_import_export, :started, project: project, relation: 'issues', updated_at: 1.hour.ago)
        end

        let(:merge_requests_export) do
          create(:bulk_import_export, :started, project: project, relation: 'merge_requests', updated_at: 2.hours.ago)
        end

        let(:labels_export) do
          create(:bulk_import_export, :finished, project: project, relation: 'labels', updated_at: 3.hours.ago)
        end

        it 'returns true when at least one non-stale export has user contributions' do
          expect(worker.send(:exports_still_processing?)).to be true
        end

        it 'returns false when all exports with user contributions are stale' do
          issues_export.update!(updated_at: 7.hours.ago)
          merge_requests_export.update!(updated_at: 8.hours.ago)

          expect(worker.send(:exports_still_processing?)).to be false
        end
      end

      context 'with batched exports' do
        let(:batched_export) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'issues')
        end

        let!(:recent_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export, batch_number: 1)
        end

        let!(:older_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export, batch_number: 2, updated_at: 2.hours.ago)
        end

        context 'when batches are not timed out' do
          it 'returns true' do
            expect(worker.send(:exports_still_processing?)).to be true
          end
        end

        context 'when batches are all timed out' do
          it 'returns false' do
            recent_export_batch.update!(updated_at: 7.hours.ago)

            expect(worker.send(:exports_still_processing?)).to be false
          end
        end

        context 'with mixed batch statuses' do
          let!(:non_batched_export) do
            create(:bulk_import_export, :started, project: project, relation: 'merge_requests', updated_at: 7.hours.ago)
          end

          it 'returns true when any batched export has non-timed out batches' do
            expect(worker.send(:exports_still_processing?)).to be true
          end
        end
      end

      context 'with batched export that has user contributions but timed-out batches' do
        let!(:batched_export) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'issues', updated_at: 1.hour.ago)
        end

        let!(:older_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export, batch_number: 1, updated_at: 2.hours.ago)
        end

        it 'returns false' do
          expect(worker.send(:exports_still_processing?)).to be false
        end
      end

      context 'with multiple batched exports with different statuses' do
        let(:batched_export_one) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'issues',
            updated_at: 1.hour.ago)
        end

        let(:batched_export_two) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'merge_requests',
            updated_at: 1.hour.ago)
        end

        let!(:older_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export_one, batch_number: 1,
            updated_at: 2.hours.ago)
        end

        let!(:recent_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export_two, batch_number: 2)
        end

        it 'returns true if any export has active batches' do
          expect(worker.send(:exports_still_processing?)).to be true
        end
      end

      context 'with exports at the timeout boundary' do
        let!(:boundary_export) do
          create(:bulk_import_export, :started, project: project, relation: 'issues', updated_at: 6.hours.ago)
        end

        it 'considers exports exactly at the timeout boundary as stale' do
          expect(worker.send(:exports_still_processing?)).to be false
        end
      end

      context 'with batched export without user contributions' do
        let!(:batched_export) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'labels', updated_at: 1.hour.ago)
        end

        it 'skips the export and returns false' do
          expect(worker.send(:exports_still_processing?)).to be false
        end
      end

      context 'with combination of batched and non-batched exports' do
        let!(:batched_export) do
          create(:bulk_import_export, :started, :batched, project: project, relation: 'issues', updated_at: 7.hours.ago)
        end

        let!(:non_batched_export) do
          create(:bulk_import_export, :started, project: project, relation: 'merge_requests', updated_at: 4.hours.ago)
        end

        let!(:recent_export_batch) do
          create(:bulk_import_export_batch, :started, export: batched_export, batch_number: 1, updated_at: 3.hours.ago)
        end

        it 'returns true if either type of export is still processing' do
          expect(worker.send(:exports_still_processing?)).to be true
        end
      end
    end
  end
end
