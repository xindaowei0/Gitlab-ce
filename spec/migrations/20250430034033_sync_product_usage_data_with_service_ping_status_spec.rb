# frozen_string_literal: true

require 'spec_helper'

require_migration!

RSpec.describe SyncProductUsageDataWithServicePingStatus, feature_category: :database do
  let(:application_settings_table) { table(:application_settings) }

  describe '#up' do
    context 'when there are no application settings' do
      it 'does not raise an error' do
        expect { migrate! }.not_to raise_error
      end
    end

    context 'when usage_ping_enabled is FALSE' do
      let!(:application_settings) do
        application_settings_table.create!(usage_ping_enabled: false)
      end

      it 'sets gitlab_product_usage_data_enabled to FALSE' do
        expect { migrate! }
          .to change { application_settings.reload.service_ping_settings }
          .from({})
          .to({ 'gitlab_product_usage_data_enabled' => false })
      end

      context 'and service_ping_settings has existing values' do
        before do
          application_settings_table.update!(
            service_ping_settings: { 'existing_setting' => 'value' }
          )
        end

        it 'preserves existing settings and sets gitlab_product_usage_data_enabled to FALSE' do
          expect { migrate! }
            .to change { application_settings.reload.service_ping_settings }
            .from({ 'existing_setting' => 'value' })
            .to({ 'existing_setting' => 'value', 'gitlab_product_usage_data_enabled' => false })
        end

        context 'when gitlab_product_usage_data_enabled is already present' do
          before do
            application_settings_table.update!(
              service_ping_settings: {
                'existing_setting' => 'value',
                'gitlab_product_usage_data_enabled' => true
              }
            )
          end

          it 'overwrites gitlab_product_usage_data_enabled to FALSE' do
            expect { migrate! }
              .to change { application_settings.reload.service_ping_settings }
              .from({ 'existing_setting' => 'value', 'gitlab_product_usage_data_enabled' => true })
              .to({ 'existing_setting' => 'value', 'gitlab_product_usage_data_enabled' => false })
          end
        end
      end
    end

    context 'when usage_ping_enabled is TRUE' do
      let!(:application_settings) do
        application_settings_table.create!(usage_ping_enabled: true)
      end

      it 'does not change service_ping_settings' do
        expect { migrate! }
          .not_to change { application_settings.reload.service_ping_settings }
      end

      context 'and service_ping_settings has existing values' do
        before do
          application_settings_table.update!(
            service_ping_settings: {
              'existing_setting' => 'value',
              'gitlab_product_usage_data_enabled' => true
            }
          )
        end

        it 'preserves existing settings' do
          expect { migrate! }
            .not_to change { application_settings.reload.service_ping_settings }
        end
      end
    end

    context 'with multiple application settings records' do
      let!(:application_settings1) do
        application_settings_table.create!(usage_ping_enabled: false)
      end

      let!(:application_settings2) do
        application_settings_table.create!(usage_ping_enabled: true)
      end

      before do
        application_settings2.update!(
          service_ping_settings: { 'gitlab_product_usage_data_enabled' => true }
        )
      end

      it 'only updates records where usage_ping_enabled is false' do
        migrate!

        expect(application_settings1.reload.service_ping_settings)
          .to eq({ 'gitlab_product_usage_data_enabled' => false })

        expect(application_settings2.reload.service_ping_settings)
          .to eq({ 'gitlab_product_usage_data_enabled' => true })
      end
    end
  end

  describe '#down' do
    it 'is a no-op' do
      application_settings_table.create!(
        usage_ping_enabled: false,
        service_ping_settings: { 'gitlab_product_usage_data_enabled' => false }
      )

      schema_migrate_down!

      expect(application_settings_table.first.service_ping_settings)
        .to eq({ 'gitlab_product_usage_data_enabled' => false })
    end
  end
end
