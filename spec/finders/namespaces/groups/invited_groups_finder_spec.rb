# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Namespaces::Groups::InvitedGroupsFinder, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be(:current_user) { user }
  let_it_be(:another_user) { create(:user) }
  let_it_be(:group) { create(:group, :private, owners: user, name: "group") }
  let_it_be(:shared_group) { create(:group, :private, owners: user, name: "shared group") }
  let_it_be(:other_group) { create(:group, :public, owners: user, name: "other group") }
  let_it_be(:another_group) { create(:group, :private, name: "another group") }

  let(:params) { {} }

  subject(:results) { described_class.new(group, current_user, params).execute }

  before do
    create(:group_group_link, shared_group: group, shared_with_group: shared_group)
    create(:group_group_link, shared_group: group, shared_with_group: other_group)
    create(:group_group_link, shared_group: group, shared_with_group: another_group)
  end

  describe '#execute' do
    context 'when the user has permission to read the group' do
      let(:current_user) { user }

      it 'returns the shared groups which is public or visible to the user' do
        expect(results).to contain_exactly(shared_group, other_group)
      end
    end

    context 'when the user does not have permission to read the group' do
      let(:current_user) { another_user }

      it 'returns no groups' do
        expect(results).to be_empty
      end
    end

    context 'with search filter' do
      let(:params) { { search: "other group" } }

      it 'filters by search term' do
        expect(results).to contain_exactly(other_group)
      end
    end
  end
end
