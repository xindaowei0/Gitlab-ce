# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Groups > Usage Quotas', :js, feature_category: :consumables_cost_management do
  let(:group) { create(:group) }
  let(:user) { create(:user) }
  let(:sub_group) { create(:group, parent: group) }

  before do
    group.add_owner(user)
    sign_in(user)
  end

  describe 'Usage Quotas menu item' do
    it 'is linked within the group settings dropdown' do
      visit edit_group_path(group)

      within_testid('super-sidebar') do
        expect(page).to have_link('Usage Quotas')
      end
    end

    context 'when accessing subgroup' do
      it 'does not show the subbgroup usage qutoas' do
        visit usage_quotas_page(sub_group)

        expect(page).to have_title('Not Found')
      end
    end
  end
end
