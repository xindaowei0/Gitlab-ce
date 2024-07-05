# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::ResolveVulnerabilitiesForRemovedAnalyzers,
  feature_category: :static_application_security_testing do
  let(:detected_state) { described_class::Migratable::Enums::Vulnerability.vulnerability_states[:detected] }
  let(:resolved_state) { described_class::Migratable::Enums::Vulnerability.vulnerability_states[:resolved] }
  let(:mitigating_control_dismissal_reason) { 2 }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:users) { table(:users) }
  let(:scanners) { table(:vulnerability_scanners) }
  let(:scanner) { scanners.create!(project_id: project.id, external_id: 'external_id', name: 'Test Scanner') }
  let(:vulnerabilities) { table(:vulnerabilities) }
  let(:vulnerability_reads) { table(:vulnerability_reads) }
  let(:vulnerability_findings) { table(:vulnerability_occurrences) }
  let(:vulnerability_occurrence_identifiers) { table(:vulnerability_occurrence_identifiers) }
  let(:vulnerability_identifiers) { table(:vulnerability_identifiers) }
  let(:vulnerability_state_transitions) { table(:vulnerability_state_transitions) }
  let(:vulnerability_statistics) { table(:vulnerability_statistics) }
  let(:notes) { table(:notes) }
  let(:system_note_metadata) { table(:system_note_metadata) }

  let(:namespace) { namespaces.create!(name: 'user', path: 'user') }
  let(:project) { projects.create!(namespace_id: namespace.id, project_namespace_id: namespace.id) }
  let(:vulnerability_resolved_by_user) { Users::Internal.security_bot }
  let(:vulnerability_created_by_user) do
    users.create!(username: 'john_doe', email: 'johndoe@gitlab.com', projects_limit: 10)
  end

  let(:removed_scanners) do
    %w[
      eslint
      gosec
      bandit
      security_code_scan
      brakeman
      flawfinder
      mobsf
      njsscan
      nodejs-scan
      phpcs_security_audit
    ]
  end

  let(:active_scanners) do
    %w[
      semgrep
      gemnasium
      trivy
      gemnasium-maven
    ]
  end

  shared_context 'with vulnerability data' do # rubocop:disable RSpec/MultipleMemoizedHelpers -- we need to satifsy foreign keys
    let!(:vulnerabilities_to_resolve) do
      removed_scanners.map do |external_id|
        create_vulnerability(project_id: project.id, external_id: external_id)
      end
    end

    let!(:vulnerabilities_not_to_resolve) do
      active_scanners.map do |external_id|
        create_vulnerability(project_id: project.id, external_id: external_id, severity: :medium)
      end
    end
  end

  describe "#perform", feature_category: :static_application_security_testing do
    subject(:perform_migration) do
      described_class.new(
        start_id: vulnerability_reads.minimum(:id),
        end_id: vulnerability_reads.maximum(:id),
        batch_table: :vulnerability_reads,
        batch_column: :id,
        sub_batch_size: vulnerability_reads.count,
        pause_ms: 0,
        connection: ActiveRecord::Base.connection
      ).perform
    end

    include_context 'with vulnerability data'

    context 'for vulnerability resolution' do
      it 'resolves vulnerabilities for removed scanners' do
        count = vulnerabilities_to_resolve.length
        expect { perform_migration }.to change {
          vulnerabilities_to_resolve.map { |v| v[:vulnerability].reload.state }
        }
        .from([detected_state] * count).to([resolved_state] * count)

        common_expected_attributes = {
          state: resolved_state,
          resolved_by_id: vulnerability_resolved_by_user.id,
          resolved_at: be_a_kind_of(Time)
        }

        expected_vulnerabilities = vulnerabilities_to_resolve.map do
          have_attributes(**common_expected_attributes)
        end

        expect(vulnerabilities.where(id: vulnerabilities_to_resolve.map { |v| v[:vulnerability].id }))
          .to contain_exactly(*expected_vulnerabilities)
      end

      it 'resolves vulnerability_reads for removed scanners' do
        count = vulnerabilities_to_resolve.length
        expect { perform_migration }.to  change {
          vulnerabilities_to_resolve.map { |v| v[:vulnerability_read].reload.state }
        }
        .from([detected_state] * count).to([resolved_state] * count)
      end

      it 'does not resolve vulnerabilities or vulnerability_reads for active scanners' do
        count = vulnerabilities_not_to_resolve.length
        expect { perform_migration }.to not_change {
          vulnerabilities_not_to_resolve.map { |v| v[:vulnerability].reload.state }
        }
        .from([detected_state] * count)
        .and not_change { vulnerabilities_not_to_resolve.map { |v| v[:vulnerability_read].reload.state } }
        .from([detected_state] * count)
      end
    end

    context 'for vulnerability state transitions' do
      it 'creates vulnerability state transitions for the resolved vulnerabilities' do
        expect { perform_migration }.to change { vulnerability_state_transitions.count }
          .from(0).to(vulnerabilities_to_resolve.count)

        common_expected_attributes = {
          comment: described_class::RESOLVED_VULNERABILITY_COMMENT,
          from_state: detected_state,
          to_state: resolved_state,
          author_id: vulnerability_resolved_by_user.id,
          project_id: project.id,
          dismissal_reason: be_nil,
          created_at: be_a_kind_of(Time),
          updated_at: be_a_kind_of(Time)
        }

        expected_state_transitions = vulnerabilities_to_resolve.map do |vulnerability|
          have_attributes(**common_expected_attributes, vulnerability_id: vulnerability[:vulnerability].id)
        end

        expect(vulnerability_state_transitions.all).to contain_exactly(*expected_state_transitions)
      end
    end

    context 'for system notes' do
      it 'creates system notes for the resolved vulnerabilities' do
        expect { perform_migration }.to change { notes.count }
          .from(0).to(vulnerabilities_to_resolve.count)

        note_html = '<p data-sourcepos="1:1-1:257" dir="auto">This vulnerability was automatically ' \
          'resolved because it was created by an analyzer that has been removed from GitLab SAST. ' \
          'For details about this change, see <a href="https://docs.gitlab.com/ee/update/deprecations.html' \
          '#sast-analyzer-coverage-changing-in-gitlab-170" rel="nofollow noreferrer noopener" ' \
          'target="_blank">https://docs.gitlab.com/ee/update/deprecations.html' \
          '#sast-analyzer-coverage-changing-in-gitlab-170</a>.</p>'

        common_expected_attributes = {
          note: described_class::RESOLVED_VULNERABILITY_COMMENT,
          project_id: project.id,
          author_id: Users::Internal.security_bot.id,
          discussion_id: /[a-f0-9]{40}/,
          cached_markdown_version: (described_class::Migratable::Gitlab::MarkdownCache::CACHE_COMMONMARK_VERSION << 16),
          note_html: note_html,
          noteable_type: 'Vulnerability',
          created_at: be_a_kind_of(Time),
          updated_at: be_a_kind_of(Time)
        }

        expected_notes = vulnerabilities_to_resolve.map do |vulnerability|
          have_attributes(**common_expected_attributes, noteable_id: vulnerability[:vulnerability].id)
        end

        expect(notes.all).to contain_exactly(*expected_notes)
      end

      it 'creates system note metadata for the resolved vulnerabilities' do
        expect { perform_migration }.to change { system_note_metadata.count }
          .from(0).to(vulnerabilities_to_resolve.count)

        common_expected_attributes = {
          action: 'vulnerability_resolved',
          created_at: be_a_kind_of(Time),
          updated_at: be_a_kind_of(Time)
        }

        expected_system_note_metadata = notes.all.map do |note|
          have_attributes(**common_expected_attributes, note_id: note.id)
        end

        expect(system_note_metadata.all).to contain_exactly(*expected_system_note_metadata)
      end
    end

    context 'for vulnerability_read dismissal_reason' do
      it 'nullifies the dismissal_reason of vulnerability_reads for removed scanners' do
        count = vulnerabilities_to_resolve.length
        expect { perform_migration }.to change {
          vulnerabilities_to_resolve.map { |v| v[:vulnerability_read].reload.dismissal_reason }
        }
        .from([mitigating_control_dismissal_reason] * count).to([nil] * count)
      end

      it 'does not alter the dismissal_reason of vulnerability_reads for active scanners' do
        count = vulnerabilities_not_to_resolve.length
        expect { perform_migration }.to not_change {
          vulnerabilities_not_to_resolve.map { |v| v[:vulnerability_read].reload.dismissal_reason }
        }
        .from([mitigating_control_dismissal_reason] * count)
      end
    end

    context 'for vulnerability_statistics' do
      context 'when there are no vulnerability_statistics records' do
        it 'creates a vulnerability_statistics record' do
          expect { perform_migration }.to change { vulnerability_statistics.count }.from(0).to(1)

          expect(vulnerability_statistics.first).to have_attributes(
            total: 0,
            critical: 0,
            high: 0,
            medium: 0,
            low: 0,
            unknown: 0,
            info: 0,
            letter_grade: 0,
            project_id: project.id
          )
        end
      end

      context 'when there are vulnerability_statistics records' do
        let(:num_vulnerabilities) { vulnerabilities_to_resolve.length + vulnerabilities_not_to_resolve.length }

        before do
          vulnerability_statistics.create!(
            project_id: project.id,
            critical: vulnerabilities_to_resolve.length,
            medium: vulnerabilities_not_to_resolve.length,
            total: num_vulnerabilities,
            letter_grade: described_class::Migratable::Vulnerabilities::Statistic.letter_grades[:f]
          )
        end

        it 'subtracts the number of resolved vulnerabilities from the total number of vulnerabilities' do
          expect { perform_migration }.to change { vulnerability_statistics.first.reload.total }
            .from(num_vulnerabilities).to(vulnerabilities_not_to_resolve.length)
        end

        it 'subtracts the num of resolved vulnerabilities from the num of vulnerabilities for the severity level' do
          expect { perform_migration }.to change { vulnerability_statistics.first.reload.critical }
            .from(vulnerabilities_to_resolve.length).to(0)
        end

        it 'adjusts the letter_grade to reflect the current vulnerabilities' do
          expect { perform_migration }.to change { vulnerability_statistics.first.reload.letter_grade }
            .from(described_class::Migratable::Vulnerabilities::Statistic.letter_grades[:f])
            .to(described_class::Migratable::Vulnerabilities::Statistic.letter_grades[:c])
        end
      end
    end
  end

  private

  def create_vulnerability(project_id:, external_id:, severity: :critical)
    scanner = scanners.create!(project_id: project_id, external_id: external_id, name: "Scanner #{external_id}")
    severity_level = described_class::Migratable::Enums::Vulnerability.severity_levels[severity]

    identifier = vulnerability_identifiers.create!(
      project_id: project_id,
      external_id: "CVE-2018-1234",
      external_type: "CVE",
      name: "CVE-2018-1234",
      fingerprint: SecureRandom.hex(20)
    )

    finding = vulnerability_findings.create!(
      project_id: project_id,
      scanner_id: scanner.id,
      severity: severity_level,
      confidence: 2, # unknown,
      report_type: 99, # generic
      primary_identifier_id: identifier.id,
      project_fingerprint: SecureRandom.hex(20),
      location_fingerprint: SecureRandom.hex(20),
      uuid: SecureRandom.uuid,
      name: "CVE-2018-1234",
      raw_metadata: "{}",
      metadata_version: "test:1.0"
    )

    vulnerability = vulnerabilities.create!(
      project_id: project_id,
      author_id: vulnerability_created_by_user.id,
      title: 'Vulnerability 1',
      severity: severity_level,
      confidence: 1,
      report_type: 1,
      state: detected_state,
      finding_id: finding.id
    )

    vulnerability_read = vulnerability_reads.create!(
      dismissal_reason: mitigating_control_dismissal_reason,
      vulnerability_id: vulnerability.id,
      namespace_id: project.namespace_id,
      project_id: project_id,
      scanner_id: scanner.id,
      report_type: 1,
      severity: severity_level,
      state: detected_state,
      uuid: SecureRandom.uuid,
      archived: false,
      traversal_ids: []
    )

    { vulnerability: vulnerability, vulnerability_read: vulnerability_read }
  end
end
