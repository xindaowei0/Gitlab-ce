# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Namespaces::Projects::InvitedGroupsFinder, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be(:current_user) { user }
  let_it_be(:another_user) { create(:user) }
  let_it_be(:group) { create(:group, owners: user) }
  let_it_be(:project) { create(:project, owners: user) }
  let(:group_access) { Gitlab::Access::DEVELOPER }
  let(:params) { {} }

  subject(:results) { described_class.new(project, current_user, params).execute }

  before do
    create(:project_group_link, group: group, project: project, group_access: group_access)
  end

  describe '#execute' do
    context 'when the user has permission to read the group' do
      let(:current_user) { user }

      it 'returns the shared groups which is public or visible to the user' do
        expect(results).to contain_exactly(group)
      end
    end

    context 'when the user does not have permission to read the group' do
      let(:current_user) { another_user }

      it 'returns no groups' do
        expect(results).to be_empty
      end
    end
  end
end
