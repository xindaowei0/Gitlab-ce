# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::Metadata::GroupNamespaceMetadataType, feature_category: :groups_and_projects do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  it_behaves_like "expose all metadata info fields for the namespace"

  shared_examples "group namespace metadata info values" do
    it_behaves_like "common namespace metadata info values"

    where(:field, :value) do
      :default_branch | nil
      :is_issue_repositioning_disabled |
        lazy do
          namespace.root_ancestor.issue_repositioning_disabled?
        end
      :show_new_work_item | lazy { can?(user, :create_work_item, namespace) }
      :has_projects |
        lazy do
          GroupProjectsFinder.new(group: namespace, current_user: user).execute.exists?
        end
      :namespace_id | lazy { namespace.id.to_s }
    end

    with_them do
      it "expects to return the right value" do
        expect(resolve_field(field, namespace, current_user: user)).to eq(value)
      end
    end
  end

  context "when fetching public group" do
    let_it_be(:namespace) { create(:group, :public) }

    before_all do
      namespace.add_developer(user)
    end

    it_behaves_like "group namespace metadata info values"
  end

  context "when fetching private group" do
    let_it_be(:namespace) { create(:group, :private) }

    context "when user is not member of the group" do
      it_behaves_like "group namespace metadata info values"
    end

    context "when user is member of the group" do
      before_all do
        namespace.add_developer(user)
      end

      it_behaves_like "group namespace metadata info values"
    end
  end

  describe '#show_new_work_item' do
    context 'when group is archived' do
      let(:namespace) { create(:group) }

      before do
        allow(namespace).to receive(:self_or_ancestors_archived?).and_return(true)
      end

      it 'returns false' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: user)).to be(false)
      end
    end

    context 'when user has permission to create work items' do
      let(:namespace) { create(:group) }
      let(:owner_user) { create(:user) }

      before do
        namespace.add_owner(owner_user)
        # Stub the Ability check to return true
        allow(Ability).to receive(:allowed?)
          .with(owner_user, :create_work_item, namespace)
          .and_return(true)
      end

      it 'returns true when user can create work items' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: owner_user)).to be(true)
      end
    end

    context 'when user is not signed in' do
      let(:namespace) { create(:group) }

      it 'returns false' do
        expect(resolve_field(:show_new_work_item, namespace, current_user: nil)).to be(false)
      end
    end
  end
end
