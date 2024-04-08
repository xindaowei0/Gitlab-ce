# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Build::Rules::Rule::Clause::Exists, feature_category: :pipeline_composition do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :small_repo, files: { 'helm/helm_file.txt' => '' }) }
  let_it_be(:other_project) { create(:project, :small_repo, files: { 'file.txt' => '' }) }

  let(:variable_key) { 'VAR' }
  let(:variable_value) { 'helm' }
  let(:variables) do
    Gitlab::Ci::Variables::Collection.new([{ key: variable_key, value: variable_value, masked: true }])
  end

  let(:globs) {}
  let(:project_path) {}
  let(:ref) {}
  let(:clause) { { paths: globs, project: project_path, ref: ref }.compact }

  before_all do
    other_project.repository.add_branch(user, 'new_branch', other_project.default_branch)
    other_project.repository.create_file(user, 'file_on_new_branch.txt', '', message: 'Test', branch_name: 'new_branch')
  end

  describe '#satisfied_by?' do
    subject(:satisfied_by?) { described_class.new(clause).satisfied_by?(nil, context) }

    before do
      allow(context).to receive(:variables).and_return(variables)
    end

    context 'when there are no globs' do
      let(:globs) { [] }
      let(:project_path) { 'temp' } # Remove when FF `ci_support_rules_exists_paths_and_project` is removed
      let(:context) { Gitlab::Ci::Config::External::Context.new(project: project) }

      it { is_expected.to be_falsey }

      it 'does not fetch worktree paths' do
        expect(context).not_to receive(:top_level_worktree_paths)

        satisfied_by?
      end
    end

    shared_examples 'a rules:exists with a context' do
      it_behaves_like 'a glob matching rule' do
        let(:project) { create(:project, :small_repo, files: files) }
      end

      context 'when a file path has a variable' do
        let(:globs) { ['$VAR/**/*'] }
        let(:variable_value) { 'helm' }

        context 'when the variable matches' do
          it { is_expected.to be_truthy }
        end

        context 'when the variable does not match' do
          let(:variable_key) { 'OTHER_VAR' }

          it { is_expected.to be_falsey }
        end
      end

      context 'when the pattern comparision limit is reached' do
        let_it_be(:project) { create(:project, :repository) }
        let(:globs) { ['*definitely_not_a_matching_glob*'] }

        before do
          stub_const('Gitlab::Ci::Build::Rules::Rule::Clause::Exists::MAX_PATTERN_COMPARISONS', 2)
          expect(File).to receive(:fnmatch?).twice.and_call_original
        end

        it { is_expected.to be_truthy }
      end
    end

    # Merge this into 'a rules:exists with a context' when FF `ci_support_rules_exists_paths_and_project` is removed
    shared_examples 'when rules:exists:project is provided' do
      let(:globs) { ['file.txt'] }
      let(:project_path) { other_project.full_path }

      context 'when the user has access to the project' do
        before_all do
          other_project.add_developer(user)
        end

        it { is_expected.to be_truthy }

        context 'when the file does not exist on the project' do
          let(:globs) { ['file_does_not_exist.txt'] }

          it { is_expected.to be_falsey }
        end

        context 'when the project path contains a variable' do
          let(:variable_value) { other_project.full_path }
          let(:project_path) { '$VAR' }

          it { is_expected.to be_truthy }
        end

        context 'when the project path is invalid' do
          let(:project_path) { 'invalid/path' }

          it 'raises an error' do
            expect { satisfied_by? }.to raise_error(
              Gitlab::Ci::Build::Rules::Rule::Clause::ParseError,
              "rules:exists:project `#{project_path}` is not a valid project path"
            )
          end

          context 'when the project path contains a masked variable' do
            let(:variable_value) { 'my_secret_value' }
            let(:project_path) { 'invalid/path/$VAR' }

            it 'raises an error with the variable masked' do
              expect { satisfied_by? }.to raise_error(
                Gitlab::Ci::Build::Rules::Rule::Clause::ParseError,
                "rules:exists:project `invalid/path/xxxxxxxxxxxxxxx` is not a valid project path"
              )
            end
          end
        end

        context 'with ref:' do
          let(:globs) { ['file_on_new_branch.txt'] }
          let(:ref) { 'new_branch' }

          it { is_expected.to be_truthy }

          context 'when the file does not exist on the ref' do
            let(:ref) { other_project.commit.sha }

            it { is_expected.to be_falsey }
          end

          context 'when the ref contains a variable' do
            let(:variable_value) { 'new_branch' }
            let(:ref) { '$VAR' }

            it { is_expected.to be_truthy }
          end

          context 'when the ref is invalid' do
            let(:ref) { 'invalid/ref' }

            it 'raises an error' do
              expect { satisfied_by? }.to raise_error(
                Gitlab::Ci::Build::Rules::Rule::Clause::ParseError,
                "rules:exists:ref `#{ref}` is not a valid ref in project `#{other_project.full_path}`"
              )
            end

            context 'raises an error with the variable masked' do
              let(:variable_value) { 'my_secret_value' }
              let(:ref) { 'invalid/ref/$VAR' }

              it 'raises an error' do
                expect { satisfied_by? }.to raise_error(
                  Gitlab::Ci::Build::Rules::Rule::Clause::ParseError,
                  "rules:exists:ref `invalid/ref/xxxxxxxxxxxxxxx` is not a valid ref " \
                  "in project `#{other_project.full_path}`"
                )
              end
            end
          end
        end
      end

      context 'when the user does not have access to the project' do
        it 'raises an error' do
          expect { satisfied_by? }.to raise_error(
            Gitlab::Ci::Build::Rules::Rule::Clause::ParseError,
            "rules:exists:project access denied to project `#{other_project.full_path}`"
          )
        end
      end
    end

    context 'when the rules are being evaluated at job level' do
      let(:pipeline) { build(:ci_pipeline, project: project, sha: project.commit.sha, user: user) }
      let(:context) { Gitlab::Ci::Build::Context::Build.new(pipeline) }

      it_behaves_like 'a rules:exists with a context'
      it_behaves_like 'when rules:exists:project is provided'
    end

    context 'when the rules are being evaluated for an entire pipeline' do
      let(:pipeline) { build(:ci_pipeline, project: project, sha: project.commit.sha, user: user) }
      let(:context) { Gitlab::Ci::Build::Context::Global.new(pipeline, yaml_variables: {}) }

      it_behaves_like 'a rules:exists with a context'
      it_behaves_like 'when rules:exists:project is provided'
    end

    context 'when rules are being evaluated with `include`' do
      let(:context) do
        Gitlab::Ci::Config::External::Context.new(
          project: project, sha: project&.commit&.sha, user: user, variables: variables)
      end

      it_behaves_like 'a rules:exists with a context'
      it_behaves_like 'when rules:exists:project is provided'

      context 'when context has no project' do
        let(:globs) { ['Dockerfile'] }
        let(:project) {}

        it { is_expected.to be_falsey }
      end
    end

    context 'when FF `ci_support_rules_exists_paths_and_project` is disabled' do
      before do
        stub_feature_flags(ci_support_rules_exists_paths_and_project: false)
      end

      let(:clause) { globs }

      context 'when there are no globs' do
        let(:globs) { [] }
        let(:context) { Gitlab::Ci::Config::External::Context.new(project: project, sha: project.commit.sha) }

        it { is_expected.to be_falsey }

        it 'fetches worktree paths' do
          expect(context).to receive(:top_level_worktree_paths).once

          satisfied_by?
        end
      end

      context 'when the rules are being evaluated at job level' do
        it_behaves_like 'a rules:exists with a context' do
          let(:pipeline) { build(:ci_pipeline, project: project, sha: project.repository.commit.sha) }
          let(:context) { Gitlab::Ci::Build::Context::Build.new(pipeline, sha: project.repository.commit.sha) }
        end
      end

      context 'when the rules are being evaluated for an entire pipeline' do
        it_behaves_like 'a rules:exists with a context' do
          let(:pipeline) { build(:ci_pipeline, project: project, sha: project.repository.commit.sha) }
          let(:context) { Gitlab::Ci::Build::Context::Global.new(pipeline, yaml_variables: {}) }
        end
      end

      context 'when rules are being evaluated with `include`' do
        let(:context) { Gitlab::Ci::Config::External::Context.new(project: project, sha: sha) }

        it_behaves_like 'a rules:exists with a context' do
          let(:sha) { project.repository.commit.sha }
        end

        context 'when context has no project' do
          let(:globs) { ['Dockerfile'] }
          let(:project) {}
          let(:sha) { 'abc1234' }

          it { is_expected.to eq(false) }
        end
      end
    end
  end
end
