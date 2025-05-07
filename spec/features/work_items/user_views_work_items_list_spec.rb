# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Work Items List', :js, feature_category: :team_planning do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group, :public) }
  let_it_be(:project) { create(:project, :public, group: group) }

  context 'when user is signed in as owner' do
    before_all do
      stub_feature_flags(work_item_planning_view: true)
      group.add_owner(user)
    end

    before do
      sign_in(user)

      visit project_work_items_path(project)

      wait_for_all_requests
    end

    it 'shows message when there are no items in the list' do
      expect(page).to have_content("No results found")
    end

    context 'when the work items list page renders' do
      let_it_be(:issue) { create(:work_item, :issue, project: project, title: 'issue') }
      let_it_be(:task) { create(:work_item, :task, project: project, title: 'task') }
      let_it_be(:incident) { create(:work_item, :incident, project: project, title: 'incident') }

      it 'shows actions based on user permissions' do
        expect(page).to have_button('New item')
        expect(page).to have_button('Bulk edit')
      end

      it 'displays the recent history widget when configured' do
        within_testid('issuable-search-container') do
          expect(page).to have_selector('[data-testid="history-icon"]')
        end
      end
    end
  end

  context 'when user is not signed in' do
    let_it_be(:confidential_issue) do
      create(:work_item, :issue, :confidential, project: project, title: 'Confidential issue')
    end

    before do
      stub_feature_flags(work_item_planning_view: true)

      visit project_work_items_path(project)

      wait_for_all_requests
    end

    it 'shows actions based on user permissions' do
      expect(page).not_to have_button('New item')
      expect(page).not_to have_button('Bulk edit')
    end

    it 'does not show confidential items' do
      expect(page).not_to have_content(confidential_issue.title)
    end
  end
end
