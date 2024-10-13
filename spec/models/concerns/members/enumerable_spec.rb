# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Members::Enumerable, feature_category: :cell do
  using RSpec::Parameterized::TableSyntax

  let_it_be(:group) { create(:group) }
  let_it_be(:owner) { create(:group_member, :owner, :confirmed, group: group).user }
  let_it_be(:maintainer) { create(:group_member, :maintainer, :confirmed, group: group).user }
  let_it_be(:invited) { create(:group_member, :invited, group: group, user: create(:user)).user }
  let_it_be(:requested) { create(:group_member, :access_request, group: group).user }

  shared_context 'with filters table' do
    where(:filters, :included_members, :excluded_members) do
      nil | [ref(:owner), ref(:maintainer)] | [ref(:invited), ref(:requested)]
      { access_level: GroupMember::OWNER } | [ref(:owner)] | [ref(:maintainer), ref(:invited), ref(:requested)]
      { access_level: GroupMember::MAINTAINER } | [ref(:maintainer)] | [ref(:owner), ref(:invited), ref(:requested)]
    end
  end

  describe '#each_member_user' do
    include_context 'with filters table'

    with_them do
      it 'iterates over selected users' do
        users = []

        group.each_member_user(filters) { |user| users << user }

        expect(users).to include(*included_members)
        expect(users).not_to include(*excluded_members)
      end
    end
  end

  describe '#map_member_user' do
    include_context 'with filters table'

    with_them do
      it 'maps selected users', :aggregate_failures do
        users = group.map_member_user(filters, &:name)

        expect(users).to include(*included_members.map(&:name))
        expect(users).not_to include(*excluded_members.map(&:name))
      end
    end
  end

  describe '#pluck_member_user' do
    include_context 'with filters table'

    with_them do
      it 'plucks single value from selected users', :aggregate_failures do
        names = group.pluck_member_user(:name, filters: filters)

        expect(names).to include(*included_members.map(&:name))
        expect(names).not_to include(*excluded_members.map(&:name))
      end

      it 'plucks multiple values from selected users', :aggregate_failures do
        values = group.pluck_member_user(:name, :email, filters: filters)

        expect(values).to include(*included_members.map { |user| [user.name, user.email] })
        expect(values).not_to include(*excluded_members.map { |user| [user.name, user.email] })
      end
    end
  end
end
