# frozen_string_literal: true

require 'fast_spec_helper'
require 'gitlab/dangerfiles/spec_helper'
require_relative '../../../tooling/danger/compliance_controls'
require_relative '../../../tooling/danger/project_helper'

RSpec.describe Tooling::Danger::ComplianceControls, feature_category: :compliance_management do
  include_context "with dangerfile"

  subject(:compliance_controls) { fake_danger.new(helper: fake_helper) }

  let(:fake_danger) { DangerSpecHelper.fake_danger.include(described_class) }
  let(:file_diffs) { {} }
  let(:fake_project_helper) { instance_double(Tooling::Danger::ProjectHelper) }
  let(:yaml_path) { described_class::YAML_PATH }
  let(:project_fields_path) { described_class::PROJECT_FIELDS_PATH }
  let(:schema_path) { described_class::SCHEMA_PATH }
  let(:controls_path) { described_class::CONTROLS_PATH }
  let(:modified_files) { [] }

  before do
    stub_const('Diff', Struct.new(:patch))
    stub_const('Git', Struct.new(:modified_files, :diffs) do
      def diff_for_file(file)
        Diff.new(diffs[file])
      end
    end)

    allow(fake_helper).to receive_messages(git: Git.new(modified_files, file_diffs), stable_branch?: false,
      modified_files: modified_files)
    allow(fake_helper).to receive(:diff_for_file) do |file|
      file_diffs[file]
    end
  end

  describe '#check_compliance_controls' do
    subject(:check_compliance_controls) { compliance_controls.check_compliance_controls }

    context 'when there are no compliance-related changes' do
      let(:modified_files) { ['app/models/user.rb'] }

      it 'does not warn' do
        expect(compliance_controls).not_to receive(:warn)
        check_compliance_controls
      end
    end

    context 'when YAML is modified but ProjectFields is not' do
      let(:modified_files) { [yaml_path] }
      let(:file_diffs) do
        {
          yaml_path => <<~DIFF
            +  new_control_name:
            +    name: New Control Name
            +    type: boolean
            +    compliant_value: true
            +    compliant_operator: "="
            +    field_method: new_control_method?
            +    enum_value: 44
          DIFF
        }
      end

      it 'warns about missing implementation' do
        expect(compliance_controls).to receive(:warn).with(described_class::COMPLIANCE_CONTROLS_WARNING)
        expect(compliance_controls).to receive(:markdown).with(
          a_string_including("New control methods added to YAML")
        )
        check_compliance_controls
      end
    end

    context 'when ProjectFields is modified but YAML is not' do
      let(:modified_files) { [project_fields_path] }
      let(:file_diffs) do
        {
          project_fields_path => <<~DIFF
            +        def new_control_method?(project, _context = {})
            +          # Implementation
            +          true
            +        end
          DIFF
        }
      end

      it 'warns about missing YAML update' do
        expect(compliance_controls).to receive(:warn).with(described_class::COMPLIANCE_CONTROLS_WARNING)
        expect(compliance_controls).to receive(:markdown).with(
          a_string_including("New methods in `ProjectFields`, but YAML wasn't updated")
        )
        check_compliance_controls
      end
    end

    context 'when YAML and ProjectFields are modified but JSON files are not regenerated' do
      let(:modified_files) { [yaml_path, project_fields_path] }
      let(:file_diffs) do
        {
          yaml_path => <<~DIFF
            +  new_control_name:
            +    name: New Control Name
            +    type: boolean
            +    compliant_value: true
            +    compliant_operator: "="
            +    field_method: new_control_method?
            +    enum_value: 44
          DIFF
        }
      end

      it 'warns about missing schema regeneration' do
        expect(compliance_controls).to receive(:warn).with(described_class::COMPLIANCE_CONTROLS_WARNING)
        expect(compliance_controls).to receive(:markdown).with(
          a_string_including("weren't updated. Run: `bin/rake compliance_management:control_schema:generate`")
        )
        check_compliance_controls
      end
    end

    context 'when JSON files are modified directly without YAML changes' do
      let(:modified_files) { [schema_path, controls_path] }

      it 'warns about direct JSON modification' do
        expect(compliance_controls).to receive(:warn).with(described_class::COMPLIANCE_CONTROLS_WARNING)
        expect(compliance_controls).to receive(:markdown).with(
          a_string_including("Generated JSON files were modified directly")
        )
        check_compliance_controls
      end
    end

    context 'when all files are properly updated' do
      let(:modified_files) { [yaml_path, project_fields_path, schema_path, controls_path] }
      let(:file_diffs) do
        {
          yaml_path => <<~DIFF
            +  new_control_name:
            +    name: New Control Name
            +    type: boolean
            +    compliant_value: true
            +    compliant_operator: "="
            +    field_method: new_control_method?
            +    enum_value: 44
          DIFF
        }
      end

      it 'does not warn' do
        expect(compliance_controls).not_to receive(:warn)
        check_compliance_controls
      end
    end

    context 'when on a stable branch' do
      let(:modified_files) { [yaml_path] }

      before do
        allow(fake_helper).to receive(:stable_branch?).and_return(true)
      end

      it 'does not perform checks' do
        expect(compliance_controls).not_to receive(:warn)
        check_compliance_controls
      end
    end
  end
end
