# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::UpdateSbomComponentsNameBasedOnPep503, feature_category: :software_composition_analysis do
  let(:components) { table(:sbom_components) }

  before do
    %w[aws-cdk.region-info azure.identity backports.cached-property backports.csv].each do |input_name|
      components.create!(name: input_name, purl_type: 8, component_type: 0)
    end
  end

  describe '#perform' do
    subject(:perform_migration) do
      described_class.new(
        start_id: components.first.id,
        end_id: components.last.id,
        batch_table: :sbom_components,
        batch_column: :id,
        sub_batch_size: components.count,
        pause_ms: 0,
        connection: ActiveRecord::Base.connection
      ).perform
    end

    let(:expected_names) { %w[aws-cdk-region-info azure-identity backports-cached-property backports-csv] }

    it 'updates name according to PEP 0503' do
      perform_migration

      expect(components.pluck(:name)).to eq(expected_names)
    end
  end
end
