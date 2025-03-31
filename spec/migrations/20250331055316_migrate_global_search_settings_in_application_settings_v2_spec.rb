# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe MigrateGlobalSearchSettingsInApplicationSettingsV2, feature_category: :global_search do
  let!(:application_setting) { table(:application_settings).create! }

  describe '#down' do
    let(:migration) { described_class.new }

    context 'when search settings is already set' do
      it 'does not update the search settings' do
        migration.up
        expect { migration.down }.to change { application_setting.reload.search }.to({})
      end
    end
  end

  describe '#up' do
    context 'when search is not already set' do
      before do
        stub_feature_flags(block_anonymous_global_searches: true)
      end

      it 'migrates search from the feature flags in the application_settings successfully' do
        expected_settings = if ::Gitlab.ee?
                              {
                                'global_search_limited_indexing_enabled' => false,
                                'global_search_block_anonymous_searches_enabled' => true
                              }
                            else
                              {
                                'global_search_block_anonymous_searches_enabled' => true
                              }
                            end

        expect { migrate! }.to change {
          application_setting.reload.search
        }.to include(expected_settings)
      end
    end
  end
end
