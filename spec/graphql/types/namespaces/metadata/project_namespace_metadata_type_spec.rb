# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::Metadata::ProjectNamespaceMetadataType, feature_category: :groups_and_projects do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  it_behaves_like "expose all metadata info fields for the namespace"

  shared_examples "project namespace metadata info values" do
    it_behaves_like "common namespace metadata info values"

    where(:field, :value) do
      :default_branch | lazy { project.default_branch_or_main }
      :is_issue_repositioning_disabled |
        lazy do
          project.root_namespace.issue_repositioning_disabled?
        end
      :has_projects | nil
      :namespace_id | lazy { project.namespace.id.to_s }
    end

    with_them do
      it { expect(resolve_field(field, namespace, current_user: user)).to eq(value) }
    end
  end

  context "when fetching public project" do
    let_it_be(:group) { create(:group, :public) }
    let_it_be(:project) { create(:project, :public, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    it_behaves_like "project namespace metadata info values"
  end

  context "when fetching private project" do
    let_it_be(:group) { create(:group, :private) }
    let_it_be(:project) { create(:project, :private, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    context "when user is not a member of the project" do
      it_behaves_like "project namespace metadata info values"
    end

    context "when user is a member of the project" do
      before_all do
        project.add_developer(user)
      end

      it_behaves_like "project namespace metadata info values"
    end
  end

  describe '#show_new_work_item' do
    let_it_be(:group) { create(:group) }
    let_it_be_with_reload(:project) { create(:project, group: group) }
    let_it_be(:namespace) { project.project_namespace }
    let_it_be(:test_user) { create(:user) }

    context 'when project is archived' do
      before do
        project.update!(archived: true)
      end

      it 'returns false' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: test_user)).to be(false)
      end
    end

    context 'when user is not signed in' do
      before do
        project.update!(visibility_level: Gitlab::VisibilityLevel::PUBLIC)
      end

      it 'returns true for public projects' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: nil)).to be(true)
      end
    end

    context 'when user can create work items' do
      before do
        project.add_developer(test_user) # rubocop:disable RSpec/BeforeAllRoleAssignment -- Does not work in before_all
        allow(Ability).to receive(:allowed?)
          .with(test_user, :create_work_item, project)
          .and_return(true)
      end

      it 'returns true' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: test_user)).to be(true)
      end
    end

    context 'when user cannot create work items' do
      before do
        allow(Ability).to receive(:allowed?)
          .with(test_user, :create_work_item, project)
          .and_return(false)
      end

      it 'returns false' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: test_user)).to be(false)
      end
    end
  end

  describe '#default_branch' do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    context 'when project has a default branch' do
      before do
        allow(project).to receive(:default_branch_or_main).and_return('main')
      end

      it 'returns the default branch' do
        expect(resolve_field(:default_branch, namespace, current_user: user)).to eq('main')
      end
    end

    context 'when project has no default branch' do
      before do
        allow(project).to receive(:default_branch_or_main).and_return(nil)
      end

      it 'returns nil' do
        expect(resolve_field(:default_branch, namespace, current_user: user)).to be_nil
      end
    end
  end
end
