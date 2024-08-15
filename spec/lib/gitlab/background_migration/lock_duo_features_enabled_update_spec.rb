# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::LockDuoFeaturesEnabledUpdate, feature_category: :ai_abstraction_layer do
  let(:namespaces) { table(:namespaces) }
  let(:namsespace_test) { namespaces.create!(name: 'test', path: 'test', type: 'Group') }
  let(:namespace_settings) { table(:namespace_settings) }

  let(:duo_features_reset) do
    namespace_settings.create!(
      namespace_id: namsespace_test.id,
      lock_duo_features_enabled: true,
      duo_features_enabled: true
    )
  end

  let(:migration_job) do
    described_class.new(
      start_id: duo_features_reset.id,
      end_id: duo_features_reset.id,
      batch_table: :namespace_settings,
      batch_column: :namespace_id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    )
  end

  describe '#filter_batch' do
    it 'filters out where lock_duo_features_enabled is true and duo_features_enabled is true' do
      expect(migration_job.filter_batch(namespace_settings)).to contain_exactly(duo_features_reset)
    end
  end

  describe '#perform' do
    subject(:perform_migration) { migration_job.perform }

    context 'when lock_duo_features_enabled is `true` and duo_features_enabled is `true' do
      it 'changes lock_duo_features_enabled to `false`' do
        expect { perform_migration }.to change {
                                          duo_features_reset.reload.lock_duo_features_enabled
                                        }.from(true).to(false)
      end
    end

    context 'when lock_duo_features_enabled is `false` or duo_features_enabled is `false`' do
      before do
        duo_features_reset.update!(lock_duo_features_enabled: false, duo_features_enabled: false)
      end

      it 'does not change lock_duo_features_enabled when `false` or duo_features_enabled is `false`' do
        expect { perform_migration }.not_to change { duo_features_reset.reload.lock_duo_features_enabled }
      end
    end
  end
end
