# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillFindingNewUuid, feature_category: :vulnerability_management do
  include BatchedBackgroundMigrationHelpers::V1::TableHelpers

  tables :organizations, :namespaces, :projects, :vulnerability_scanners, :vulnerability_identifiers,
    :vulnerability_occurrences, :security_project_tracked_contexts

  configure_table :vulnerability_scanners, database: :sec
  configure_table :vulnerability_identifiers, database: :sec
  configure_table :vulnerability_occurrences, database: :sec
  configure_table :security_project_tracked_contexts, database: :sec

  let(:now) { Time.zone.now.round(6) }

  let!(:organization) { organizations.create!(name: 'test', path: 'test') }

  let!(:namespace) do
    namespaces.create!(name: 'test', path: 'test', organization_id: organization.id)
  end

  let!(:project) do
    projects.create!(
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      organization_id: organization.id,
      name: 'test',
      path: 'test'
    )
  end

  let!(:tracked_context) do
    security_project_tracked_contexts.create!(
      project_id: project.id,
      context_type: 0,
      ref: 'refs/heads/main'
    )
  end

  let!(:scanner) do
    vulnerability_scanners.create!(
      created_at: now,
      updated_at: now,
      project_id: project.id,
      external_id: 'semgrep',
      name: 'Semgrep'
    )
  end

  let!(:identifier) do
    vulnerability_identifiers.create!(
      created_at: now,
      updated_at: now,
      project_id: project.id,
      fingerprint: 'abc123',
      external_type: 'CWE',
      external_id: 'CWE-1',
      name: 'Injection'
    )
  end

  let!(:finding_with_context_no_uuid) do
    create_finding(
      security_project_tracked_context_id: tracked_context.id,
      location_fingerprint: 'loc1'
    )
  end

  let!(:finding_with_context_and_uuid) do
    finding = create_finding(
      security_project_tracked_context_id: tracked_context.id,
      location_fingerprint: 'loc2'
    )
    finding.update!(new_uuid: SecureRandom.uuid)
    finding
  end

  let!(:finding_without_context) do
    create_finding(
      security_project_tracked_context_id: nil,
      location_fingerprint: 'loc3'
    )
  end

  subject(:perform_migration) do
    described_class.new(
      start_id: vulnerability_occurrences.minimum(:id),
      end_id: vulnerability_occurrences.maximum(:id),
      batch_table: :vulnerability_occurrences,
      batch_column: :id,
      sub_batch_size: 100,
      pause_ms: 0,
      connection: SecApplicationRecord.connection
    ).perform
  end

  it 'backfills new_uuid for findings with context and no existing new_uuid' do
    expect { perform_migration }
      .to change { finding_with_context_no_uuid.reload.new_uuid }.from(nil)
      .and not_change { finding_with_context_and_uuid.reload.new_uuid }
      .and not_change { finding_without_context.reload.new_uuid }
  end

  it 'generates the correct UUID based on finding attributes and context' do
    perform_migration

    expected_uuid = Gitlab::UUID.v5(
      [
        finding_with_context_no_uuid.report_type,
        identifier.fingerprint,
        finding_with_context_no_uuid.location_fingerprint,
        project.id,
        tracked_context.id
      ].join('-')
    )

    expect(finding_with_context_no_uuid.reload.new_uuid).to eq(expected_uuid)
  end

  private

  def create_finding(security_project_tracked_context_id:, location_fingerprint:)
    vulnerability_occurrences.create!(
      created_at: now,
      updated_at: now,
      uuid: SecureRandom.uuid,
      severity: 1,
      report_type: 1,
      project_id: project.id,
      scanner_id: scanner.id,
      primary_identifier_id: identifier.id,
      location_fingerprint: location_fingerprint,
      name: 'Test vulnerability',
      metadata_version: '1',
      security_project_tracked_context_id: security_project_tracked_context_id
    )
  end
end
