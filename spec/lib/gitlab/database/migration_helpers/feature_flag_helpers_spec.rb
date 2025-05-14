# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::MigrationHelpers::FeatureFlagHelpers, feature_category: :database do
  include Database::TableSchemaHelpers
  include Database::TriggerHelpers
  include MigrationsHelpers

  let(:model) do
    ActiveRecord::Migration.new.extend(described_class)
  end

  before do
    allow(model).to receive(:puts)
  end

  describe '#feature_flag_state?' do
    let(:feature_flag_name) { 'test_feature_flag' }
    let_it_be(:feature_gates) { table(:feature_gates) }

    context 'when feature flag is enabled' do
      it 'returns true' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'true')

        expect(model.feature_flag_state(feature_flag_name)).to be true
      end
    end

    context 'when feature flag is disabled' do
      it 'returns false' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'false')

        expect(model.feature_flag_state(feature_flag_name)).to be false
      end
    end

    context 'when feature flag is not set' do
      it 'returns nil' do
        expect(model.feature_flag_state(feature_flag_name)).to be_nil
      end
    end
  end

  describe '#feature_flag_enabled?' do
    let(:feature_flag_name) { 'test_feature_flag' }
    let_it_be(:feature_gates) { table(:feature_gates) }

    context 'when feature flag is enabled' do
      it 'returns true' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'true')

        expect(model.feature_flag_enabled?(feature_flag_name)).to be true
      end
    end

    context 'when feature flag is disabled' do
      it 'returns false' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'false')

        expect(model.feature_flag_enabled?(feature_flag_name)).to be false
      end
    end

    context 'when feature flag is not set' do
      it 'returns false' do
        expect(model.feature_flag_enabled?(feature_flag_name)).to be false
      end
    end
  end

  describe '#feature_flag_disabled?' do
    let(:feature_flag_name) { 'test_feature_flag' }
    let_it_be(:feature_gates) { table(:feature_gates) }

    context 'when feature flag is disabled' do
      it 'returns true' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'false')

        expect(model.feature_flag_disabled?(feature_flag_name)).to be true
      end
    end

    context 'when feature flag is enabled' do
      it 'returns false' do
        feature_gates.create!(feature_key: feature_flag_name, key: 'boolean', value: 'true')

        expect(model.feature_flag_disabled?(feature_flag_name)).to be false
      end
    end

    context 'when feature flag is not set' do
      it 'returns false' do
        expect(model.feature_flag_disabled?(feature_flag_name)).to be false
      end
    end
  end
end
