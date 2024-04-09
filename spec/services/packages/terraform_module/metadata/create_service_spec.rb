# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::TerraformModule::Metadata::CreateService, feature_category: :package_registry do
  let_it_be(:package) { create(:terraform_module_package) }
  let_it_be(:metadata_hash) { Gitlab::Json.parse(fixture_file('packages/terraform_module/metadata.json')) }

  subject(:service) { described_class.new(package, metadata_hash).execute }

  describe '#execute' do
    context 'with valid metadata' do
      it 'creates a new metadata' do
        expect { service }.to change { Packages::TerraformModule::Metadatum.count }.by(1)
        expect(service).to be_success
      end
    end

    context 'with existing metadata' do
      before do
        create(:terraform_module_metadatum, package: package)
      end

      it 'updates the existing metadata' do
        expect(package.terraform_module_metadatum.fields).not_to eq(metadata_hash)

        expect { service }.not_to change { Packages::TerraformModule::Metadatum.count }
        expect(service).to be_success
        expect(package.terraform_module_metadatum.fields).to eq(metadata_hash)
      end
    end

    context 'with invalid metadata' do
      let(:metadata_hash) { { foo: 'bar' } }

      it 'does not create a new metadata and tracks the exception' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception).with(
          instance_of(ActiveRecord::RecordInvalid),
          class: described_class.name,
          package_id: package.id
        )

        expect { service }.not_to change { Packages::TerraformModule::Metadatum.count }
        expect(service).to be_error
      end
    end
  end
end
