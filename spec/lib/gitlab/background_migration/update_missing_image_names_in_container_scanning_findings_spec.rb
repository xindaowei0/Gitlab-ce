# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::UpdateMissingImageNamesInContainerScanningFindings, feature_category: :vulnerability_management do
  let(:vulnerability_occurrences) { table(:vulnerability_occurrences) }
  let(:vulnerability_identifiers) { table(:vulnerability_identifiers) }
  let(:vulnerability_scanners) { table(:vulnerability_scanners) }
  let(:organizations) { table(:organizations) }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }

  let(:image_name) { 'vulnerables/web-dvwa' }
  let(:json_location) do
    {
      image: image_name,
      dependency: {
        package: { name: 'apache2-utils' },
        version: '2.4.25-3+deb9u5'
      },
      operating_system: 'debian 9.5'
    }.to_json
  end

  let(:json_empty_location) do
    {}.to_json
  end

  let(:container_scanning_type) { 2 }

  let!(:organization) { organizations.create!(name: 'Organization', path: 'organization') }
  let!(:namespace) { namespaces.create!(name: 'Test', path: 'test', type: 'Group', organization_id: organization.id) }

  let!(:project) do
    projects.create!(
      organization_id: organization.id,
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      name: 'test project',
      path: 'test-project'
    )
  end

  let!(:scanner) do
    vulnerability_scanners.create!(
      project_id: project.id,
      external_id: 'trivy',
      name: 'Trivy'
    )
  end

  let!(:identifier) do
    vulnerability_identifiers.create!(
      project_id: project.id,
      fingerprint: SecureRandom.hex(20),
      external_type: 'cve',
      external_id: 'CVE-2019-12345',
      name: 'CVE-2019-12345'
    )
  end

  let!(:base_attributes) do
    {
      project_id: project.id,
      scanner_id: scanner.id,
      primary_identifier_id: identifier.id,
      severity: 1,
      metadata_version: '15.0',
      raw_metadata: '{}',
      project_fingerprint: ''
    }
  end

  let!(:valid_finding) do
    vulnerability_occurrences.create!(
      base_attributes.merge(
        report_type: container_scanning_type,
        name: 'CVE-2019-12345 in :1.0',
        location_fingerprint: Digest::SHA256.hexdigest('CVE-2019-12345 in :1.0-fingerprint'),
        location: json_location,
        uuid: SecureRandom.uuid
      )
    )
  end

  let!(:finding_with_no_image) do
    vulnerability_occurrences.create!(
      base_attributes.merge(
        report_type: container_scanning_type,
        name: 'CVE-2019-54321 in :1.0',
        location_fingerprint: Digest::SHA256.hexdigest('CVE-2019-54321 in :1.0-fingerprint'),
        location: json_empty_location,
        uuid: SecureRandom.uuid
      )
    )
  end

  let!(:non_container_scanning_finding) do
    vulnerability_occurrences.create!(
      base_attributes.merge(
        report_type: 1, # not container_scanning
        name: 'CVE-2019-11111 in :1.0',
        location_fingerprint: Digest::SHA256.hexdigest('CVE-2019-11111 in :1.0-fingerprint'),
        location: json_location,
        uuid: SecureRandom.uuid
      )
    )
  end

  let!(:finding_with_non_matching_name) do
    vulnerability_occurrences.create!(
      base_attributes.merge(
        report_type: container_scanning_type,
        name: 'CVE-2019-22222 in some other format',
        location_fingerprint: Digest::SHA256.hexdigest('CVE-2019-22222-fingerprint'),
        location: json_location,
        uuid: SecureRandom.uuid
      )
    )
  end

  describe '#perform' do
    subject(:background_migration) do
      described_class.new(
        start_id: vulnerability_occurrences.minimum(:id),
        end_id: vulnerability_occurrences.maximum(:id),
        batch_table: :vulnerability_occurrences,
        batch_column: :id,
        sub_batch_size: 100,
        pause_ms: 0,
        connection: vulnerability_occurrences.connection
      )
    end

    it 'updates valid vulnerability' do
      expect { background_migration.perform }.to change {
        valid_finding.reload.name
      }.from("CVE-2019-12345 in :1.0").to("CVE-2019-12345 in #{image_name}:1.0")
      .and change { valid_finding.reload.location_fingerprint }
      .and change { valid_finding.reload.uuid }
    end

    it 'skips records with missing image in location' do
      expect { background_migration.perform }.not_to change {
        finding_with_no_image.reload.attributes
      }
    end

    it 'skips non-container-scanning vulnerability' do
      expect { background_migration.perform }.not_to change {
        non_container_scanning_finding.reload.attributes
      }
    end

    it 'skips vulnerability with non-matching name pattern' do
      expect { background_migration.perform }.not_to change {
        finding_with_non_matching_name.reload.attributes
      }
    end
  end
end
