# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::UnifiedAssociations::MigrationStatus, feature_category: :team_planning do
  describe '.use_work_items_for_labels?' do
    subject(:use_work_items_for_labels) { described_class.use_work_items_for_labels? }

    let_it_be(:migration_class) { 'MigrateEpicLabelLinksToWorkItems' }
    let_it_be(:cache_key) { "work_items:unified_associations:#{migration_class}" }

    context 'when migration is finished' do
      let_it_be(:migration) { create(:batched_background_migration, :finished, job_class_name: migration_class) }

      it { is_expected.to be true }

      it 'caches the result in Rails cache' do
        expect(Rails.cache).to receive(:fetch).with(cache_key, expires_in: 12.hours).and_call_original

        use_work_items_for_labels
      end

      it 'caches the result in SafeRequestStore' do
        expect(Gitlab::SafeRequestStore).to receive(:fetch).with(cache_key).and_call_original

        use_work_items_for_labels
      end

      context 'when result is already cached in SafeRequestStore' do
        before do
          allow(Gitlab::SafeRequestStore).to receive(:fetch).with(cache_key).and_return(true)
        end

        it 'does not query Rails cache' do
          expect(Rails.cache).not_to receive(:fetch)

          expect(use_work_items_for_labels).to be true
        end
      end

      context 'when result is already cached in Rails cache' do
        before do
          allow(Rails.cache).to receive(:fetch).with(cache_key, expires_in: 12.hours).and_return(true)
        end

        it 'does not query the database' do
          expect(Gitlab::Database::BackgroundMigration::BatchedMigration).not_to receive(:for_job_class)

          expect(use_work_items_for_labels).to be true
        end
      end
    end

    context 'when migration is finalizing' do
      let_it_be(:migration) { create(:batched_background_migration, :finalizing, job_class_name: migration_class) }

      it { is_expected.to be false }
    end

    context 'when migration is finalized' do
      let_it_be(:migration) { create(:batched_background_migration, :finalized, job_class_name: migration_class) }

      it { is_expected.to be true }
    end

    context 'when migration is active' do
      let_it_be(:migration) { create(:batched_background_migration, :active, job_class_name: migration_class) }

      it { is_expected.to be false }
    end

    context 'when migration is paused' do
      let(:migration) { create(:batched_background_migration, :paused, job_class_name: migration_class) }

      it { is_expected.to be false }
    end

    context 'when migration has failed' do
      let(:migration) { create(:batched_background_migration, :failed, job_class_name: migration_class) }

      it { is_expected.to be false }
    end

    context 'when migration does not exist' do
      it { is_expected.to be false }
    end
  end
end
