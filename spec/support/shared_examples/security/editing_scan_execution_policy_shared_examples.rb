# frozen_string_literal: true

# Requires the url to the policy editor:
# - user to be logged in with the correct permissions
# - the page to be the policy editor
RSpec.shared_examples 'editing scan execution policy with valid properties' do
  it "saves a policy with a new name" do
    within_testid('policies-list') do
      find_by_testid('base-dropdown-toggle', match: :first).click
      click_link 'Edit'
    end

    fill_in _('Name'), with: 'New name'

    click_button _('Update via merge request')

    expect(page).to have_current_path(project_merge_request_path(policy_management_project, 1))
  end
end

# Requires the url to the policy editor:
# - user to be logged in with the correct permissions
# - the page to be the policy editor
RSpec.shared_examples 'editing scan execution policy with invalid properties' do
  it "fails to save existing policy without name field" do
    within_testid('policies-list') do
      find_by_testid('base-dropdown-toggle', match: :first).click
      click_link 'Edit'
    end

    fill_in _('Name'), with: ''

    click_button _('Update via merge request')

    expect(page).to have_content('Empty policy name')
  end
end
