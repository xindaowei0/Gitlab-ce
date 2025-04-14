# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::PermissionTypes::Group, feature_category: :groups_and_projects do
  include GraphqlHelpers

  it 'has the correct permissions' do
    expected_permissions = [
      :read_group, :create_projects, :create_custom_emoji, :remove_group, :view_edit_page, :can_leave
    ]

    expected_permissions.each do |permission|
      expect(described_class).to have_graphql_field(permission)
    end
  end

  describe '#can_leave' do
    let_it_be(:user) { create(:user) }
    let_it_be(:group) { create(:group) }
    let_it_be(:group_member) { create(:group_member, group: group, user: user) }

    subject { resolve_field(:can_leave, group, current_user: user) }

    context 'when user has destroy_group_member ability' do
      it 'resolves to true' do
        expect(user).to receive(:can?).with(:destroy_group_member, group_member).and_return(true)

        is_expected.to be(true)
      end
    end

    context 'when user has no destroy_group_member ability' do
      it 'resolves to false' do
        expect(user).to receive(:can?).with(:destroy_group_member, group_member).and_return(false)

        is_expected.to be(false)
      end
    end
  end
end
