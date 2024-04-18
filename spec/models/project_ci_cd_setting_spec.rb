# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ProjectCiCdSetting, feature_category: :continuous_integration do
  using RSpec::Parameterized::TableSyntax

  describe 'validations' do
    it 'validates default_git_depth is between 0 and 1000 or nil' do
      expect(subject).to validate_numericality_of(:default_git_depth)
        .only_integer
        .is_greater_than_or_equal_to(0)
        .is_less_than_or_equal_to(1000)
        .allow_nil
    end
  end

  describe '#pipeline_variables_minimum_override_role' do
    describe '#update ci_cd_settings restrict_user_defined_variables' do
      let_it_be(:project) { create(:project) }

      where(:stored_restrict_user_defined_variables,
        :stored_pipeline_variables_minimum_override_role,
        :updated_restrict_user_defined_variables,
        :expected_by_passed_pipeline_variables_minimum_override_role,
        :expected_updated_pipeline_variables_minimum_override_role) do
        false        | nil     | false | 'developer'  | 'developer'
        true         | nil     | false | 'maintainer' | 'developer'
        false        | nil     | true  | 'developer'  | 'maintainer'
        true         | nil     | true  | 'maintainer' | 'maintainer'
        false        | 'owner' | false | 'owner'      | 'developer'
        false        | 'owner' | true  | 'owner'      | 'maintainer'
      end

      subject { project.ci_pipeline_variables_minimum_override_role }

      with_them do
        before do
          ci_cd_settings = project.ci_cd_settings
          ci_cd_settings.restrict_user_defined_variables = stored_restrict_user_defined_variables
          ci_cd_settings.pipeline_variables_minimum_override_role = stored_pipeline_variables_minimum_override_role
          ci_cd_settings.save!
        end

        it do
          expect(project.ci_pipeline_variables_minimum_override_role.to_s)
            .to eq(expected_by_passed_pipeline_variables_minimum_override_role)
          expect(project.ci_cd_settings[:pipeline_variables_minimum_override_role])
            .to eq(stored_pipeline_variables_minimum_override_role)

          project.ci_cd_settings
            .update_attribute(:restrict_user_defined_variables, updated_restrict_user_defined_variables)
          expect(subject).to eq(expected_updated_pipeline_variables_minimum_override_role)
        end
      end
    end

    describe '#create ci_cd_settings' do
      let(:project) { build(:project) }

      context 'when restrict_user_defined_variables is requested for assignment' do
        before do
          project.build_ci_cd_settings(
            pipeline_variables_minimum_override_role: pipeline_variables_minimum_override_role,
            restrict_user_defined_variables: restrict_user_defined_variables)
          project.save!
        end

        context 'when pipeline_variables_minimum_override_role is not defined' do
          let(:pipeline_variables_minimum_override_role) { nil }

          context 'and restrict_user_defined_variables is true' do
            let(:restrict_user_defined_variables) { true }

            it 'returns a maintainer role' do
              expect(project.ci_pipeline_variables_minimum_override_role).to eq('maintainer')
            end
          end

          context 'and restrict_user_defined_variables is false' do
            let(:restrict_user_defined_variables) { false }

            it 'returns a maintainer role' do
              expect(project.ci_pipeline_variables_minimum_override_role).to eq('developer')
            end
          end
        end

        context 'when pipeline_variables_minimum_override_role is defined' do
          let(:pipeline_variables_minimum_override_role) { :owner }
          let(:restrict_user_defined_variables) { false }

          it 'returns a role based on restrict_user_defined_variables' do
            expect(project.ci_pipeline_variables_minimum_override_role).to eq('developer')
          end
        end
      end
    end

    context 'when restrict_user_defined_variables is not requested for assignment' do
      let(:project) { build(:project) }

      before do
        project.build_ci_cd_settings(pipeline_variables_minimum_override_role: pipeline_variables_minimum_override_role)
        project.save!
      end

      context 'when pipeline_variables_minimum_override_role is defined' do
        let(:pipeline_variables_minimum_override_role) { :owner }

        it 'returns a defined role' do
          expect(project.ci_pipeline_variables_minimum_override_role).to eq('owner')
        end
      end
    end
  end

  describe '#forward_deployment_enabled' do
    it 'is true by default' do
      expect(described_class.new.forward_deployment_enabled).to be_truthy
    end
  end

  describe '#separated_caches' do
    it 'is true by default' do
      expect(described_class.new.separated_caches).to be_truthy
    end
  end

  describe '#default_for_inbound_job_token_scope_enabled' do
    it { is_expected.to be_inbound_job_token_scope_enabled }
  end

  describe '#default_git_depth' do
    let(:default_value) { described_class::DEFAULT_GIT_DEPTH }

    it 'sets default value for new records' do
      project = create(:project)

      expect(project.ci_cd_settings.default_git_depth).to eq(default_value)
    end

    it 'does not set default value if present' do
      project = build(:project)
      project.build_ci_cd_settings(default_git_depth: 0)
      project.save!

      expect(project.reload.ci_cd_settings.default_git_depth).to eq(0)
    end
  end

  describe '#keep_latest_artifacts_available?' do
    let(:attrs) { { keep_latest_artifact: project_enabled } }
    let(:project_settings) { described_class.new(attrs) }

    subject { project_settings.keep_latest_artifacts_available? }

    context 'without application setting record' do
      where(:project_enabled, :result_keep_latest_artifact) do
        false        | false
        true         | true
      end

      with_them do
        it { expect(subject).to eq(result_keep_latest_artifact) }
      end
    end

    context 'with application setting record' do
      where(:instance_enabled, :project_enabled, :result_keep_latest_artifact) do
        false         | false        | false
        false         | true         | false
        true          | false        | false
        true          | true         | true
      end

      before do
        Gitlab::CurrentSettings.current_application_settings.update!(keep_latest_artifact: instance_enabled)
      end

      with_them do
        it { expect(subject).to eq(result_keep_latest_artifact) }
      end
    end
  end
end
