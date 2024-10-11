# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BatchingStrategies::PrimaryKeyBatchingStrategy, feature_category: :database do
  let(:batching_strategy) { described_class.new(connection: ActiveRecord::Base.connection) }

  describe '#next_batch' do
    let(:namespaces) { table(:namespaces) }

    let!(:namespace1) { namespaces.create!(name: 'batchtest1', path: 'batch-test1') }
    let!(:namespace2) { namespaces.create!(name: 'batchtest2', path: 'batch-test2') }
    let!(:namespace3) { namespaces.create!(name: 'batchtest3', path: 'batch-test3') }
    let!(:namespace4) { namespaces.create!(name: 'batchtest4', path: 'batch-test4') }

    it { expect(described_class).to be < Gitlab::BackgroundMigration::BatchingStrategies::BaseStrategy }

    context 'when starting on the first batch' do
      it 'returns the bounds of the next batch' do
        batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace1.id, batch_size: 3, job_arguments: [])

        expect(batch_bounds).to contain_exactly(namespace1.id, namespace3.id)
      end
    end

    context 'when additional batches remain' do
      it 'returns the bounds of the next batch' do
        batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace2.id, batch_size: 3, job_arguments: [])

        expect(batch_bounds).to contain_exactly(namespace2.id, namespace4.id)
      end
    end

    context 'when on the final batch' do
      it 'returns the bounds of the next batch' do
        batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace4.id, batch_size: 3, job_arguments: [])

        expect(batch_bounds).to contain_exactly(namespace4.id, namespace4.id)
      end
    end

    context 'when no additional batches remain' do
      it 'returns nil' do
        batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace4.id + 1, batch_size: 1, job_arguments: [])

        expect(batch_bounds).to be_nil
      end
    end

    context 'when job class supports batch scope DSL' do
      let(:job_class) do
        Class.new(Gitlab::BackgroundMigration::BatchedMigrationJob) do
          job_arguments :min_id
          scope_to ->(r) { r.where.not(type: 'Project').where('id >= ?', min_id) }
        end
      end

      it 'applies the additional scope' do
        expect(job_class).to receive(:generic_instance).and_call_original

        batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace4.id, batch_size: 3, job_arguments: [1], job_class: job_class)

        expect(batch_bounds).to contain_exactly(namespace4.id, namespace4.id)
      end

      context 'when scope has a join which makes the column name ambiguous' do
        let(:job_class) do
          Class.new(Gitlab::BackgroundMigration::BatchedMigrationJob) do
            scope_to ->(r) { r.joins('LEFT JOIN namespaces as parents ON parents.id = namespaces.parent_id') }
          end
        end

        it 'executes the correct query' do
          expect(job_class).to receive(:generic_instance).and_call_original

          batch_bounds = batching_strategy.next_batch(:namespaces, :id, batch_min_value: namespace4.id, batch_size: 3, job_arguments: [], job_class: job_class)

          expect(batch_bounds).to contain_exactly(namespace4.id, namespace4.id)
        end
      end
    end
  end

  describe '#split_job!' do
    let(:events) { table(:events) }
    let!(:events_rows) { create_list(:event, 10) }

    let(:batched_migration) { create(:batched_background_migration, batch_size: 5) }
    let!(:job1) { create(:batched_background_migration_job, batched_migration: batched_migration, min_value: events_rows.first.id, max_value: events_rows.first.id + 5, batch_size: 5) }
    let!(:job2) { create(:batched_background_migration_job, batched_migration: batched_migration, min_value: events_rows.first.id + 6, max_value: events_rows.last.id, batch_size: 5) }

    it 'splits a batched job into two smaller batched jobs' do
      job_args = {
        batched_migration: batched_migration,
        batch_size: 5
      }

      first_min_value = events_rows.first.id
      first_max_value = events_rows.first.id + 5
      second_min_value = events_rows.first.id + 6
      second_max_value = events_rows.last.id

      job1 = create(:batched_background_migration_job, **job_args.merge(min_value: first_min_value, max_value: first_max_value))
      job2 = create(:batched_background_migration_job, **job_args.merge(min_value: second_min_value, max_value: second_max_value))

      expect { batching_strategy.split_job!(job1) }.to change { batched_migration.batched_jobs.count }.by(1)

      expect(job1.reload.batch_size).to eq 2
      expect(job1.min_value).to eq first_min_value
      expect(job1.max_value).to eq first_min_value + 1

      expect(job2.reload.batch_size).to eq 5
      expect(job2.min_value).to eq second_min_value
      expect(job2.max_value).to eq second_max_value

      job3 = batched_migration.batched_jobs.last
      expect(job3.min_value).to eq first_min_value + 2
      expect(job3.max_value).to eq first_max_value
    end
  end
end
