# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemoveX509RecordsWithNullProjectId, :migration, feature_category: :source_code_management do
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:x509_certificates) { table(:x509_certificates) }
  let(:x509_issuers) { table(:x509_issuers) }
  let(:organizations) { table(:organizations) }

  let(:organization) do
    organizations.find_or_create_by!(path: 'default') do |org|
      org.name = 'default'
    end
  end

  let(:namespace) do
    namespaces.create!(name: 'Test Namespace', path: 'test-namespace', organization_id: organization.id)
  end

  let(:project_namespace) do
    namespaces.create!(
      name: 'Project Namespace',
      path: 'project-namespace',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:project) do
    projects.create!(
      namespace_id: namespace.id,
      project_namespace_id: project_namespace.id,
      organization_id: organization.id
    )
  end

  before do
    # Create x509_issuers with NULL project_id (should be deleted)
    x509_issuers.create!(
      subject_key_identifier: 'issuer1',
      subject: 'CN=Test Issuer 1',
      project_id: nil
    )

    x509_issuers.create!(
      subject_key_identifier: 'issuer2',
      subject: 'CN=Test Issuer 2',
      project_id: nil
    )

    # Create x509_issuer with valid project_id (should be preserved)
    x509_issuers.create!(
      subject_key_identifier: 'issuer3',
      subject: 'CN=Test Issuer 3',
      project_id: project.id
    )

    # Create x509_certificates with NULL project_id (should be deleted)
    x509_certificates.create!(
      x509_issuer_id: x509_issuers.first.id,
      subject_key_identifier: 'cert1',
      subject: 'CN=Test Certificate 1',
      email: 'test1@example.com',
      serial_number: 123456789,
      project_id: nil
    )

    x509_certificates.create!(
      x509_issuer_id: x509_issuers.second.id,
      subject_key_identifier: 'cert2',
      subject: 'CN=Test Certificate 2',
      email: 'test2@example.com',
      serial_number: 987654321,
      project_id: nil
    )

    # Create x509_certificate with valid project_id (should be preserved)
    x509_certificates.create!(
      x509_issuer_id: x509_issuers.third.id,
      subject_key_identifier: 'cert3',
      subject: 'CN=Test Certificate 3',
      email: 'test3@example.com',
      serial_number: 555666777,
      project_id: project.id
    )
  end

  it 'removes records with NULL project_id and preserves records with valid project_id' do
    expect { migrate! }
      .to change { x509_certificates.where(project_id: nil).count }.from(2).to(0)
      .and change { x509_issuers.where(project_id: nil).count }.from(2).to(0)
      .and not_change { x509_certificates.where.not(project_id: nil).count }
      .and not_change { x509_issuers.where.not(project_id: nil).count }
  end

  it 'handles empty x509_certificates and x509_issuers table' do
    x509_certificates.delete_all
    x509_issuers.delete_all

    expect { migrate! }.not_to raise_error
    expect(x509_certificates.count).to eq(0)
    expect(x509_issuers.count).to eq(0)
  end

  it 'handles tables with no NULL project_id records' do
    x509_certificates.where(project_id: nil).delete_all
    x509_issuers.where(project_id: nil).delete_all

    expect { migrate! }.not_to raise_error
    expect(x509_certificates.where.not(project_id: nil).count).to eq(1)
    expect(x509_issuers.where.not(project_id: nil).count).to eq(1)
  end

  it 'processes records in batches' do
    stub_const("#{described_class}::BATCH_SIZE", 2)

    (1..5).each do |i|
      x509_issuers.create!(
        subject_key_identifier: "batch_issuer_#{i}",
        subject: "CN=Batch Issuer #{i}"
      )
    end

    expect { migrate! }.to change { x509_issuers.where(project_id: nil).count }.by(-7) # 2 original + 5 new
  end
end
