# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Ci::JobTokenScope::UpdateJobTokenPolicies, feature_category: :continuous_integration do
  include GraphqlHelpers

  let(:mutation) do
    described_class.new(object: nil, context: query_context, field: nil)
  end

  describe '#resolve' do
    let_it_be(:project) do
      create(:project, ci_inbound_job_token_scope_enabled: true)
    end

    subject(:resolver) do
      mutation.resolve(**mutation_args)
    end

    shared_examples 'when user is not logged in' do
      let(:current_user) { nil }

      it 'raises error' do
        expect { resolver }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
      end
    end

    shared_examples 'when user does not have permissions to admin project' do
      let(:current_user) { create(:user, developer_of: project) }

      it 'raises error' do
        expect { resolver }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
      end
    end

    shared_examples 'when user does not have permissions to read target' do
      let(:current_user) { create(:user, maintainer_of: project) }

      it 'returns a validation error' do
        expect(resolver.fetch(:errors)).to include('You have insufficient permission to update this job token scope')
      end
    end

    shared_examples 'when target path is nil' do
      let(:target_path) { nil }

      it 'returns a validation error' do
        expect(resolver.fetch(:errors)).to include('The target does not exist')
      end
    end

    shared_examples 'when the job token scope does not exist' do
      let(:another_group) { create(:group) }
      let(:current_user) { create(:user, maintainer_of: project, guest_of: another_group) }

      let(:target_path) { another_group.full_path }

      it 'returns a validation error' do
        expect(resolver.fetch(:errors)).to include('Unable to find a job token scope for the given project & target')
      end
    end

    shared_examples 'when the policies provided are invalid' do
      let(:policies) { %w[read_issue] }

      it 'returns a validation error' do
        expect(resolver.fetch(:errors)).to include('Job token policies must be a valid json schema')
      end
    end

    shared_examples 'when feature-flag `add_policies_to_ci_job_token` is disabled' do
      before do
        stub_feature_flags(add_policies_to_ci_job_token: false)
      end

      it 'raises error' do
        expect { resolver }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
      end
    end

    context 'when policies are updated for a target project' do
      let_it_be(:target_project) { create(:project) }
      let_it_be(:target_path) { target_project.full_path }

      let_it_be(:project_scope_link) do
        create(
          :ci_job_token_project_scope_link,
          source_project: project,
          target_project: target_project,
          job_token_policies: %w[read_project],
          direction: :inbound
        )
      end

      let(:policies) { %w[read_project read_package] }

      let(:mutation_args) do
        {
          project_path: project.full_path,
          target_path: target_path,
          job_token_policies: policies
        }
      end

      it_behaves_like 'when user is not logged in'

      context 'when user is logged in' do
        it_behaves_like 'when user does not have permissions to admin project'
        it_behaves_like 'when user does not have permissions to read target'

        context 'when user has permissions to admin project and read target project' do
          let_it_be(:current_user) { create(:user, maintainer_of: project, guest_of: target_project) }

          it_behaves_like 'when target path is nil'
          it_behaves_like 'when the job token scope does not exist'
          it_behaves_like 'when feature-flag `add_policies_to_ci_job_token` is disabled'

          it 'updates policies for target project' do
            expect(resolver).to include(ci_job_token_scope: be_present, errors: be_empty)

            project_link = Ci::JobToken::ProjectScopeLink.last

            expect(project_link.source_project).to eq(project)
            expect(project_link.target_project).to eq(target_project)
            expect(project_link.job_token_policies).to eq(policies)
          end
        end
      end
    end

    context 'when policies are updated for a target group' do
      let_it_be(:target_group) { create(:group, :private) }
      let_it_be(:target_path) { target_group.full_path }

      let_it_be(:group_scope_link) do
        create(
          :ci_job_token_group_scope_link,
          source_project: project,
          target_group: target_group,
          job_token_policies: %w[read_group]
        )
      end

      let(:policies) { %w[read_group read_package] }

      let(:mutation_args) do
        {
          project_path: project.full_path,
          target_path: target_path,
          job_token_policies: policies
        }
      end

      it_behaves_like 'when user is not logged in'

      context 'when user is logged in' do
        it_behaves_like 'when user does not have permissions to admin project'
        it_behaves_like 'when user does not have permissions to read target'

        context 'when user has permissions to admin project and read target group' do
          let_it_be(:current_user) { create(:user, maintainer_of: project, guest_of: target_group) }

          it_behaves_like 'when target path is nil'
          it_behaves_like 'when the job token scope does not exist'
          it_behaves_like 'when feature-flag `add_policies_to_ci_job_token` is disabled'

          it 'updates policies for target group', :aggregate_failures do
            expect(resolver).to include(ci_job_token_scope: be_present, errors: be_empty)

            group_link = Ci::JobToken::GroupScopeLink.last

            expect(group_link.source_project).to eq(project)
            expect(group_link.target_group).to eq(target_group)
            expect(group_link.job_token_policies).to eq(policies)
          end
        end
      end
    end
  end
end
