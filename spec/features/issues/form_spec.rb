# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'New/edit issue', :js, feature_category: :team_planning do
  include ActionView::Helpers::JavaScriptHelper
  include ListboxHelpers

  let_it_be(:project)   { create(:project, :repository) }
  let_it_be(:user)      { create(:user, maintainer_of: project) }
  let_it_be(:user2)     { create(:user, maintainer_of: project) }
  let_it_be(:guest)     { create(:user, guest_of: project) }
  let_it_be(:milestone) { create(:milestone, project: project) }
  let_it_be(:label)     { create(:label, project: project) }
  let_it_be(:label2)    { create(:label, project: project) }
  let_it_be(:issue)     { create(:issue, project: project, assignees: [user], milestone: milestone) }
  let_it_be(:confidential_issue) { create(:issue, project: project, assignees: [user], milestone: milestone, confidential: true) }

  let(:current_user) { user }

  before do
    stub_licensed_features(multiple_issue_assignees: false, issue_weights: false)
    stub_feature_flags(work_item_view_for_issues: true)

    sign_in(current_user)
  end

  describe 'new issue' do
    describe 'shorten users API pagination limit' do
      before do
        # Using `allow_any_instance_of`/`and_wrap_original`, `original` would
        # somehow refer to the very block we defined to _wrap_ that method, instead of
        # the original method, resulting in infinite recursion when called.
        # This is likely a bug with helper modules included into dynamically generated view classes.
        # To work around this, we have to hold on to and call to the original implementation manually.
        original_issue_dropdown_options = FormHelper.instance_method(:assignees_dropdown_options)
        allow_any_instance_of(FormHelper).to receive(:assignees_dropdown_options).and_wrap_original do |original, *args|
          options = original_issue_dropdown_options.bind_call(original.receiver, *args)
          options[:data][:per_page] = 2

          options
        end

        stub_feature_flags(work_item_view_for_issues: false)
        visit new_project_issue_path(project)

        click_button 'Unassigned'

        wait_for_requests
      end

      it 'displays selected users even if they are not part of the original API call' do
        find('.dropdown-input-field').native.send_keys user2.name

        page.within '.dropdown-menu-user' do
          expect(page).to have_content user2.name
          click_link user2.name
        end

        click_button user2.name

        page.within '.dropdown-menu-user' do
          expect(page).to have_content user.name
          expect(find('.dropdown-menu-user a.is-active').first(:xpath, '..')['data-user-id']).to eq(user2.id.to_s)
        end
      end
    end

    describe 'single assignee' do
      before do
        visit new_project_issue_path(project)
      end

      it 'unselects other assignees when unassigned is selected' do
        within_testid('work-item-assignees') do
          click_button 'Edit'
          select_listbox_item(user2.name)

          click_button 'Edit'
          click_button 'Clear'

          expect(page).to have_text('None')
        end
      end

      it 'toggles assign to me when current user is selected and unselected' do
        within_testid('work-item-assignees') do
          expect(page).to have_button 'assign yourself'

          click_button 'Edit'
          select_listbox_item(user.name)

          expect(page).not_to have_button 'assign yourself'

          click_button 'Edit'
          click_button 'Clear'

          expect(page).to have_button 'assign yourself'
        end
      end
    end

    it 'allows user to create new issue' do
      stub_feature_flags(work_item_view_for_issues: false)
      visit new_project_issue_path(project)

      fill_in 'issue_title', with: 'title'
      fill_in 'issue_description', with: 'title'

      expect(find('a', text: 'Assign to me')).to be_visible
      click_button 'Unassigned'

      wait_for_requests

      page.within '.dropdown-menu-user' do
        click_link user2.name
      end
      expect(find('input[name="issue[assignee_ids][]"]', visible: false).value).to match(user2.id.to_s)
      page.within '.js-assignee-search' do
        expect(page).to have_content user2.name
      end
      expect(find('a', text: 'Assign to me')).to be_visible

      click_link 'Assign to me'
      assignee_ids = page.all('input[name="issue[assignee_ids][]"]', visible: false)

      expect(assignee_ids[0].value).to match(user.id.to_s)

      page.within '.js-assignee-search' do
        expect(page).to have_content user.name
      end
      expect(find('a', text: 'Assign to me', visible: false)).not_to be_visible

      click_button 'Select milestone'
      click_button milestone.title
      expect(find('input[name="issue[milestone_id]"]', visible: false).value).to match(milestone.id.to_s)
      expect(page).to have_button milestone.title

      click_button _('Select label')
      wait_for_all_requests
      within_testid('sidebar-labels') do
        click_button label.title
        click_button label2.title
        click_button _('Close')
        wait_for_requests
        within_testid('embedded-labels-list') do
          expect(page).to have_content(label.title)
          expect(page).to have_content(label2.title)
        end
      end

      click_button 'Create issue'

      page.within '.issuable-sidebar' do
        page.within '.assignee' do
          expect(page).to have_content "Assignee"
        end

        page.within '.milestone' do
          expect(page).to have_content milestone.title
        end

        page.within '.labels' do
          expect(page).to have_content label.title
          expect(page).to have_content label2.title
        end
      end

      within_testid 'breadcrumb-links' do
        issue = Issue.find_by(title: 'title')

        expect(page).to have_text("Issues #{issue.to_reference}")
      end
    end

    it 'correctly updates the dropdown toggle when removing a label' do
      visit new_project_issue_path(project)

      within_testid('work-item-labels') do
        click_button 'Edit'
        select_listbox_item(label.title)
        send_keys(:escape)

        expect(page).to have_css('.gl-label', text: label.title)

        click_button 'Edit'
        select_first_listbox_item(label.title)
        send_keys(:escape)

        expect(page).not_to have_css('.gl-label', text: label.title)
      end
    end

    it 'clears label search input field when a label is selected', :js do
      visit new_project_issue_path(project)

      within_testid('work-item-labels') do
        click_button 'Edit'
        send_keys(label.title)

        within('.gl-listbox-search') do
          expect(page).to have_button 'Clear'
        end

        select_listbox_item(label.title)

        expect(page).to have_field('Search', with: '')
        within('.gl-listbox-search') do
          expect(page).not_to have_button 'Clear'
        end
      end
    end

    it 'displays an error message when submitting an invalid form' do
      visit new_project_issue_path(project)

      click_button 'Create issue'

      expect(page).to have_text('A title is required')
    end

    it 'correctly updates the selected user when changing assignee' do
      visit new_project_issue_path(project)

      within_testid('work-item-assignees') do
        click_button 'Edit'
        select_listbox_item(user.name)

        expect(page).to have_link(user.name)

        click_button 'Edit'
        select_listbox_item(user2.name)

        expect(page).to have_link(user2.name)
      end
    end

    it 'description has autocomplete' do
      visit new_project_issue_path(project)

      fill_in 'Description', with: '@'

      expect(page).to have_css('.atwho-view')
    end

    describe 'displays issue type options in the dropdown' do
      shared_examples 'type option is visible' do |label:, identifier:|
        it "shows #{identifier} option", :aggregate_failures do
          wait_for_requests
          expect_listbox_item(label)
        end
      end

      shared_examples 'type option is missing' do |label:, identifier:|
        it "does not show #{identifier} option", :aggregate_failures do
          wait_for_requests
          expect_no_listbox_item(label)
        end
      end

      before do
        stub_feature_flags(work_item_view_for_issues: false)
        visit new_project_issue_path(project)

        page.within('.issue-form') do
          click_button 'Issue'
        end
      end

      context 'when user is guest' do
        let_it_be(:guest) { create(:user) }

        let(:current_user) { guest }

        before_all do
          project.add_guest(guest)
        end

        it_behaves_like 'type option is visible', label: 'Issue', identifier: :issue
        it_behaves_like 'type option is missing', label: 'Incident', identifier: :incident
      end

      context 'when user is reporter' do
        let_it_be(:reporter) { create(:user) }

        let(:current_user) { reporter }

        before_all do
          project.add_reporter(reporter)
        end

        it_behaves_like 'type option is visible', label: 'Issue', identifier: :issue
        it_behaves_like 'type option is visible', label: 'Incident', identifier: :incident
      end
    end

    describe 'milestone' do
      let!(:milestone) do
        create(:milestone, title: '">&lt;img src=x onerror=alert(document.domain)&gt;', project: project)
      end

      it 'escapes milestone' do
        visit new_project_issue_path(project)

        within_testid('work-item-milestone') do
          click_button 'Edit'
          select_listbox_item(milestone.title)

          expect(page).to have_link milestone.title
          expect(page).not_to have_css 'img'
        end
      end
    end

    describe 'when repository contains CONTRIBUTING.md' do
      it 'has contribution guidelines prompt' do
        stub_feature_flags(work_item_view_for_issues: false)
        visit new_project_issue_path(project)

        text = _('Please review the %{linkStart}contribution guidelines%{linkEnd} for this project.') % { linkStart: nil, linkEnd: nil }
        expect(find('#new_issue')).to have_text(text)
      end
    end
  end

  describe 'new issue with query parameters' do
    before do
      project.repository.create_file(
        current_user,
        '.gitlab/issue_templates/test_template.md',
        'description from template',
        message: 'Add test_template.md',
        branch_name: project.default_branch_or_main
      )
    end

    after do
      project.repository.delete_file(
        current_user,
        '.gitlab/issue_templates/test_template.md',
        message: 'Remove test_template.md',
        branch_name: project.default_branch_or_main
      )
    end

    it 'leaves the description blank if no query parameters are specified' do
      visit new_project_issue_path(project)

      expect(page).to have_field('Description', with: '')
    end

    it 'fills the description from the issue[description] query parameter' do
      visit new_project_issue_path(project, issue: { description: 'description from query parameter' })

      expect(page).to have_field('Description', with: 'description from query parameter')
    end

    it 'fills the description from the issuable_template query parameter', quarantine: 'https://gitlab.com/gitlab-org/gitlab/-/issues/388728' do
      visit new_project_issue_path(project, issuable_template: 'test_template')

      expect(page).to have_field('Description', with: 'description from template')
    end

    it 'fills the description from the issuable_template and issue[description] query parameters', quarantine: 'https://gitlab.com/gitlab-org/gitlab/-/issues/388728' do
      stub_feature_flags(work_item_view_for_issues: false)
      visit new_project_issue_path(project, issuable_template: 'test_template', issue: { description: 'description from query parameter' })
      wait_for_requests

      expect(find('#issue_description').value).to match('description from template\ndescription from query parameter')
    end
  end

  describe 'new issue from related issue' do
    it 'does not offer to link the new issue to any other issues if the URL parameter is absent' do
      visit new_project_issue_path(project)

      expect(page).not_to have_text 'Mark this item as related to'
    end

    context 'guest' do
      let(:current_user) { guest }

      it 'does not offer to link the new issue to an issue that the user does not have access to' do
        visit new_project_issue_path(project, { add_related_issue: confidential_issue.iid })

        expect(page).not_to have_text 'Mark this item as related to'
      end
    end

    it 'links the new issue and the issue of origin' do
      visit new_project_issue_path(project, { add_related_issue: issue.iid })

      expect(page).to have_checked_field("Mark this item as related to: issue \##{issue.iid}")
      expect(page).to have_link("\##{issue.iid}")

      fill_in 'Title', with: 'title'
      click_button 'Create issue'

      within_testid('work-item-relationships') do
        expect(page).to have_link(issue.title)
      end
    end

    it 'links the new incident and the incident of origin' do
      incident = create(:incident, project: project)
      visit new_project_issue_path(project, { add_related_issue: incident.iid })

      expect(page).to have_checked_field("Mark this item as related to: incident \##{incident.iid}")

      fill_in 'Title', with: 'title'
      click_button 'Create issue'

      within_testid('work-item-relationships') do
        expect(page).to have_link(incident.title)
      end
    end

    it 'does not link the new issue to any other issues if the checkbox is not checked' do
      visit new_project_issue_path(project, { add_related_issue: issue.iid })

      expect(page).to have_checked_field("Mark this item as related to: issue \##{issue.iid}")

      uncheck "Mark this item as related to: issue \##{issue.iid}"
      fill_in 'Title', with: 'title'
      click_button 'Create issue'

      within_testid('work-item-relationships') do
        expect(page).not_to have_link(issue.title)
      end
    end
  end

  describe 'edit issue' do
    before do
      stub_feature_flags(work_item_view_for_issues: false)
      visit edit_project_issue_path(project, issue)
    end

    it 'allows user to update issue', quarantine: 'https://gitlab.com/gitlab-org/gitlab/-/issues/435787' do
      expect(find('input[name="issue[assignee_ids][]"]', visible: false).value).to match(user.id.to_s)
      expect(find('input[name="issue[milestone_id]"]', visible: false).value).to match(milestone.id.to_s)
      expect(find('a', text: 'Assign to me', visible: false)).not_to be_visible

      page.within '.js-user-search' do
        expect(page).to have_content user.name
      end

      expect(page).to have_button milestone.title

      click_button _('Select label')

      wait_for_all_requests

      within_testid 'sidebar-labels' do
        click_button label.title
        click_button label2.title
        click_button _('Close')

        wait_for_requests

        within_testid('embedded-labels-list') do
          expect(page).to have_content(label.title)
          expect(page).to have_content(label2.title)
        end
      end

      expect(page.all('input[name="issue[label_ids][]"]', visible: false)
        .map(&:value))
        .to contain_exactly(label.id.to_s, label2.id.to_s)

      click_button 'Save changes'

      page.within '.issuable-sidebar' do
        page.within '.assignee' do
          expect(page).to have_content user.name
        end

        page.within '.milestone' do
          expect(page).to have_content milestone.title
        end

        page.within '.labels' do
          expect(page).to have_content label.title
          expect(page).to have_content label2.title
        end
      end
    end

    it 'description has autocomplete' do
      find('#issue_description').native.send_keys('')
      fill_in 'issue_description', with: '@'

      expect(page).to have_selector('.atwho-view')
    end
  end

  describe 'editing an issue by hotkey' do
    let_it_be(:issue2) { create(:issue, project: project) }

    before do
      stub_feature_flags(work_item_view_for_issues: false)
      visit project_issue_path(project, issue2)
    end

    it 'opens inline edit form with shortcut' do
      find('body').send_keys('e')

      expect(page).to have_selector('.detail-page-description form')
    end

    context 'when user has made no changes' do
      it 'let user leave the page without warnings' do
        expected_content = 'Issue created'
        expect(page).to have_content(expected_content)

        find('body').send_keys('e')

        click_link 'Homepage'

        expect(page).not_to have_content(expected_content)
      end
    end

    context 'when user has made changes' do
      it 'shows a warning and can stay on page' do
        content = 'new issue content'

        find('body').send_keys('e')
        fill_in 'issue-description', with: content

        click_link 'Homepage' do
          page.driver.browser.switch_to.alert.dismiss
        end

        click_button 'Save changes'
        wait_for_requests

        expect(page).to have_content(content)
      end

      it 'shows a warning and can leave page' do
        content = 'new issue content'
        find('body').send_keys('e')
        fill_in 'issue-description', with: content

        click_link 'Homepage' do
          page.driver.browser.switch_to.alert.dismiss
        end

        expect(page).not_to have_content(content)
      end
    end
  end

  describe 'sub-group project' do
    let(:group) { create(:group) }
    let(:nested_group_1) { create(:group, parent: group) }
    let(:sub_group_project) { create(:project, group: nested_group_1) }

    before do
      sub_group_project.add_maintainer(user)

      visit new_project_issue_path(sub_group_project)
    end

    context 'labels', :js do
      it 'creates project label from dropdown' do
        within_testid('work-item-labels') do
          click_button 'Edit'
          click_button _('Create project label')
          fill_in _('Label name'), with: 'test label'
          click_link 'Crimson'
          click_button 'Create'

          expect_listbox_item('test label')
        end
      end
    end
  end
end
