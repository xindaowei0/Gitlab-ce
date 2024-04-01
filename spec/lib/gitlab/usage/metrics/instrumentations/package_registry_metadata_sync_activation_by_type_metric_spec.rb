# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Usage::Metrics::Instrumentations::PackageRegistryMetadataSyncActivationByTypeMetric, feature_category: :software_composition_analysis do
  let(:expected_value) { %w[maven deb rpm] }
  let(:tested_purl_types) { expected_value.map { |value| ::Enums::Sbom::PURL_TYPES[value] } }

  it 'returns set values' do
    Gitlab::CurrentSettings.package_metadata_purl_types = tested_purl_types
    expect(described_class.new({}).value).to eq(expected_value)
  end
end
