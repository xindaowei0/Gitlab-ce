# frozen_string_literal: true

require 'spec_helper'
require 'digest'

RSpec.describe Gitlab::BackgroundMigration::BackcreateConanPackageReferenceAndAssociateIt, feature_category: :package_registry do
  let(:package_files) { table(:packages_package_files) }
  let(:conan_package_references) { table(:packages_conan_package_references) }
  let(:sha_attribute) { Gitlab::Database::ShaAttribute.new }
  let(:conan_file_metadatas) { table(:packages_conan_file_metadata) }
  let(:packages) { table(:packages_packages) }
  let(:projects) { table(:projects) }
  let(:namespaces) { table(:namespaces) }
  let(:organizations) { table(:organizations) }

  let(:organization) { organizations.create!(name: 'organization', path: 'organization') }
  let(:namespace) { namespaces.create!(name: 'name', path: 'path', organization_id: organization.id) }
  let(:project) do
    projects.create!(namespace_id: namespace.id, project_namespace_id: namespace.id, organization_id: organization.id)
  end

  let(:package) { packages.create!(name: 'Test Package', project_id: project.id, package_type: 3) }

  let(:sha1_reference) { Digest::SHA1.hexdigest('some_unique_value') } # rubocop:disable Fips/SHA1 -- The conan registry is not FIPS compliant
  let(:package_file) do
    package_files.create!(package_id: package.id, project_id: project.id, file_name: 'file_with_shared_reference_1',
      file: 'content_with_shared_reference_1')
  end

  let!(:conan_file_metadata) do
    conan_file_metadatas.create!(package_file_id: package_file.id, conan_file_type: 2,
      conan_package_reference: sha1_reference)
  end

  let(:package_file2) do
    package_files.create!(package_id: package.id, project_id: project.id, file_name: 'file_with_shared_reference_2',
      file: 'content_with_shared_reference_2')
  end

  let!(:conan_file_metadata2) do
    conan_file_metadatas.create!(package_file_id: package_file2.id, conan_file_type: 2,
      conan_package_reference: sha1_reference)
  end

  let(:sha1_reference2) { Digest::SHA1.hexdigest('another_unique_value') } # rubocop:disable Fips/SHA1 -- The conan registry is not FIPS compliant
  let(:package_file3) do
    package_files.create!(package_id: package.id, project_id: project.id, file_name: 'file_with_unique_reference',
      file: 'content_with_unique_reference')
  end

  let!(:conan_file_metadata3) do
    conan_file_metadatas.create!(package_file_id: package_file3.id, conan_file_type: 2,
      conan_package_reference: sha1_reference2)
  end

  let(:package_file_without_reference) do
    package_files.create!(package_id: package.id, project_id: project.id, file_name: 'file_without_reference',
      file: 'content_without_reference')
  end

  let!(:conan_file_metadata_without_reference) do
    conan_file_metadatas.create!(package_file_id: package_file_without_reference.id, conan_file_type: 1,
      conan_package_reference: nil)
  end

  describe '#perform' do
    subject(:perform_migration) do
      described_class.new(
        start_id: conan_file_metadata.id,
        end_id: conan_file_metadata3.id,
        batch_table: :packages_conan_file_metadata,
        batch_column: :id,
        sub_batch_size: 1,
        pause_ms: 0,
        connection: ApplicationRecord.connection
      ).perform
    end

    it 'creates or finds the package reference and updates the metadata file', :aggregate_failures do
      expect { perform_migration }
      .to change { conan_package_references.count }.by(2)
      .and change { conan_file_metadata.reload.package_reference_id }.from(nil)
      .and change { conan_file_metadata2.reload.package_reference_id }.from(nil)
      .and change { conan_file_metadata3.reload.package_reference_id }.from(nil)

      package_reference1 = conan_package_references.find_by(id: conan_file_metadata.package_reference_id)
      package_reference2 = conan_package_references.find_by(id: conan_file_metadata3.package_reference_id)
      expect(conan_file_metadata.reload.package_reference_id).to eq(package_reference1.id)
      expect(conan_file_metadata2.reload.package_reference_id).to eq(package_reference1.id)
      expect(conan_file_metadata3.reload.package_reference_id).to eq(package_reference2.id)
      # Can't specify that the reference is a sha attribute, so we need deserialize it manually
      expect(sha_attribute.deserialize(package_reference1.reference)).to eq(sha1_reference)
      expect(sha_attribute.deserialize(package_reference2.reference)).to eq(sha1_reference2)
    end

    it 'does not update metadata file without conan_package_reference' do
      expect { perform_migration }
      .not_to change { conan_file_metadata_without_reference.reload.package_reference_id }
    end
  end
end
